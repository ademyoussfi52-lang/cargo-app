// Responsable : Dev B (Mouhamed Ali)
// Écran : Accueil — carte + fiche glissante « Chercher un trajet » / « Publier un trajet ».
// Étape 1 : données fictives (lieux de démo, publication simulée). Étape 3 : Backend.instance.
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/lieu.dart';

enum ModeAccueil { chercher, publier }

/// Lieux proposés en attendant la carte et la recherche d'adresse (étape 1).
const lieuxDemo = [
  Lieu(adresse: "SUP'COM, Ariana", latitude: 36.8920, longitude: 10.1875),
  Lieu(adresse: 'Ariana Centre', latitude: 36.8625, longitude: 10.1956),
  Lieu(
    adresse: 'Tunis, Place Barcelone',
    latitude: 36.7955,
    longitude: 10.1806,
  ),
  Lieu(adresse: 'Les Berges du Lac 2', latitude: 36.8441, longitude: 10.2752),
  Lieu(adresse: 'La Marsa', latitude: 36.8782, longitude: 10.3247),
  Lieu(adresse: 'El Manar', latitude: 36.8380, longitude: 10.1520),
];

const _centreTunis = LatLng(36.8400, 10.2000);

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key, this.afficherCarte = true});

  /// `false` dans les tests : pas de tuiles OpenStreetMap à télécharger.
  final bool afficherCarte;

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final _carte = MapController();
  final _prix = TextEditingController(text: '5');

  ModeAccueil _mode = ModeAccueil.chercher;
  Lieu? _depart;
  Lieu? _arrivee;
  DateTime _dateHeure = _prochaineHeure();
  int _places = 3;

  static DateTime _prochaineHeure() {
    final n = DateTime.now().add(const Duration(hours: 1));
    return DateTime(n.year, n.month, n.day, n.hour);
  }

  @override
  void dispose() {
    _prix.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- actions

  Future<void> _choisirLieu({required bool depart}) async {
    final choix = await showModalBottomSheet<Lieu>(
      context: context,
      backgroundColor: CargoColors.surface,
      showDragHandle: true,
      builder: (_) => _ChoixLieuSheet(
        titre: depart ? 'Point de départ' : "Point d'arrivée",
      ),
    );
    if (!mounted || choix == null) return;
    var lieu = choix;
    if (identical(choix, _ChoixLieuSheet.surLaCarte)) {
      final l = await context.push<Lieu>(Routes.carte);
      if (!mounted || l == null) return;
      lieu = l;
    }
    setState(() => depart ? _depart = lieu : _arrivee = lieu);
    _cadrerCarte();
  }

  void _inverser() {
    setState(() {
      final d = _depart;
      _depart = _arrivee;
      _arrivee = d;
    });
  }

  void _cadrerCarte() {
    if (!widget.afficherCarte) return;
    final points = [_depart, _arrivee].whereType<Lieu>().map(_latLng).toList();
    if (points.length == 2) {
      _carte.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.fromLTRB(48, 96, 48, 420),
        ),
      );
    } else if (points.length == 1) {
      _carte.move(points.first, 14);
    }
  }

  Future<void> _choisirDateHeure() async {
    final maintenant = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dateHeure,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: maintenant.add(const Duration(days: 60)),
    );
    if (!mounted || date == null) return;
    final heure = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateHeure),
    );
    if (!mounted || heure == null) return;
    setState(
      () => _dateHeure = DateTime(
        date.year,
        date.month,
        date.day,
        heure.hour,
        heure.minute,
      ),
    );
  }

  bool _lieuxValides() {
    if (_depart != null && _arrivee != null) return true;
    _message('Choisissez un départ et une arrivée.');
    return false;
  }

  void _chercher() {
    if (!_lieuxValides()) return;
    // TODO(Dev B, étape 3) : transmettre départ / arrivée à Offres → Backend.instance.rechercherTrajets.
    context.go('${Routes.offres}?filtre=monTrajet');
  }

  void _publier() {
    if (!_lieuxValides()) return;
    final prix = double.tryParse(_prix.text.replaceAll(',', '.'));
    if (prix == null || prix < 0) {
      _message('Indiquez un prix valide.');
      return;
    }
    // TODO(Dev B, étape 3) : Backend.instance.publierTrajet(...) ;
    // si l'erreur est VERIFICATION_REQUISE → context.push(Routes.verification).
    _message(
      'Trajet publié : ${_depart!.adresse} → ${_arrivee!.adresse} (démo)',
    );
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

  // ---------------------------------------------------------------- interface

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: widget.afficherCarte
                ? _buildCarte()
                : const ColoredBox(color: CargoColors.surface2),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.58,
            minChildSize: 0.25,
            maxChildSize: 0.92,
            builder: (context, scroll) => DecoratedBox(
              decoration: const BoxDecoration(
                color: CargoColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 24)],
              ),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: _buildFiche(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarte() {
    return FlutterMap(
      mapController: _carte,
      options: const MapOptions(initialCenter: _centreTunis, initialZoom: 12),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'tn.supcom.cargo.cargo',
        ),
        if (_depart != null && _arrivee != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [_latLng(_depart!), _latLng(_arrivee!)],
                color: CargoColors.go,
                strokeWidth: 4,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (_depart != null) _repere(_depart!, CargoColors.go),
            if (_arrivee != null) _repere(_arrivee!, CargoColors.blue),
          ],
        ),
        const SimpleAttributionWidget(source: Text('OpenStreetMap')),
      ],
    );
  }

  Marker _repere(Lieu lieu, Color couleur) => Marker(
    point: _latLng(lieu),
    width: 40,
    height: 40,
    alignment: Alignment.topCenter,
    child: Icon(Icons.location_on, color: couleur, size: 40),
  );

  List<Widget> _buildFiche() {
    final publier = _mode == ModeAccueil.publier;
    return [
      Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: CargoColors.line,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        publier ? 'Proposez un trajet' : 'Où allez-vous ?',
        style: CargoTheme.display(22),
      ),
      const SizedBox(height: 16),
      SegmentedButton<ModeAccueil>(
        segments: const [
          ButtonSegment(
            value: ModeAccueil.chercher,
            icon: Icon(Icons.search),
            label: Text('Chercher'),
          ),
          ButtonSegment(
            value: ModeAccueil.publier,
            icon: Icon(Icons.add_road),
            label: Text('Publier'),
          ),
        ],
        selected: {_mode},
        showSelectedIcon: false,
        onSelectionChanged: (s) => setState(() => _mode = s.first),
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: CargoColors.go,
          selectedForegroundColor: CargoColors.goDark,
          foregroundColor: CargoColors.text2,
          side: const BorderSide(color: CargoColors.line),
        ),
      ),
      const SizedBox(height: 20),
      Stack(
        children: [
          Column(
            children: [
              _ChampLieu(
                key: const Key('champ-depart'),
                label: 'Départ',
                lieu: _depart,
                couleur: CargoColors.go,
                onTap: () => _choisirLieu(depart: true),
              ),
              const SizedBox(height: 10),
              _ChampLieu(
                key: const Key('champ-arrivee'),
                label: 'Arrivée',
                lieu: _arrivee,
                couleur: CargoColors.blue,
                onTap: () => _choisirLieu(depart: false),
              ),
            ],
          ),
          Positioned(
            right: 44,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton.filledTonal(
                tooltip: 'Inverser',
                onPressed: _inverser,
                icon: const Icon(Icons.swap_vert),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      _Tuile(
        icone: Icons.schedule,
        couleurIcone: CargoColors.amber,
        label: publier ? 'Départ le' : 'Partir vers',
        valeur: _formatDateHeure(_dateHeure),
        onTap: _choisirDateHeure,
      ),
      if (publier) ...[
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildPlaces()),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const Key('champ-prix'),
                controller: _prix,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Prix / place',
                  suffixText: 'DT',
                ),
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: 20),
      CargoButton(
        label: publier ? 'Publier le trajet' : 'Chercher un trajet',
        onPressed: publier ? _publier : _chercher,
      ),
    ];
  }

  Widget _buildPlaces() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: CargoColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CargoColors.line),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Moins de places',
            onPressed: _places > 1 ? () => setState(() => _places--) : null,
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: Text(
              '$_places place${_places > 1 ? 's' : ''}',
              key: const Key('nb-places'),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            tooltip: 'Plus de places',
            onPressed: _places < 8 ? () => setState(() => _places++) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

LatLng _latLng(Lieu l) => LatLng(l.latitude, l.longitude);

String _formatDateHeure(DateTime d) {
  String deux(int n) => n.toString().padLeft(2, '0');
  final auj = DateTime.now();
  final demain = auj.add(const Duration(days: 1));
  bool memeJour(DateTime a) =>
      a.year == d.year && a.month == d.month && a.day == d.day;
  final jour = memeJour(auj)
      ? "Aujourd'hui"
      : memeJour(demain)
      ? 'Demain'
      : '${deux(d.day)}/${deux(d.month)}';
  return '$jour · ${deux(d.hour)}:${deux(d.minute)}';
}

/// Champ « Départ » / « Arrivée » : ouvre le choix du lieu.
class _ChampLieu extends StatelessWidget {
  const _ChampLieu({
    super.key,
    required this.label,
    required this.lieu,
    required this.couleur,
    required this.onTap,
  });
  final String label;
  final Lieu? lieu;
  final Color couleur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Tuile(
      icone: Icons.circle,
      couleurIcone: couleur,
      label: label,
      valeur: lieu?.adresse,
      indication: 'Choisir un lieu',
      onTap: onTap,
    );
  }
}

class _Tuile extends StatelessWidget {
  const _Tuile({
    required this.icone,
    required this.couleurIcone,
    required this.label,
    required this.onTap,
    this.valeur,
    this.indication = '',
  });
  final IconData icone;
  final Color couleurIcone;
  final String label;
  final String? valeur;
  final String indication;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CargoColors.surface2,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CargoColors.line),
          ),
          child: Row(
            children: [
              Icon(
                icone,
                color: couleurIcone,
                size: icone == Icons.circle ? 12 : 20,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: CargoColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      valeur ?? indication,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        color: valeur == null
                            ? CargoColors.muted
                            : CargoColors.text,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: CargoColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Liste des lieux de démo + « Choisir sur la carte ».
class _ChoixLieuSheet extends StatelessWidget {
  const _ChoixLieuSheet({required this.titre});
  final String titre;

  /// Valeur renvoyée quand l'utilisateur veut placer le repère sur la carte.
  static const surLaCarte = Lieu(adresse: '', latitude: 0, longitude: 0);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(titre, style: CargoTheme.display(18)),
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined, color: CargoColors.go),
            title: const Text('Choisir sur la carte'),
            onTap: () => Navigator.pop(context, surLaCarte),
          ),
          const Divider(color: CargoColors.line),
          for (final l in lieuxDemo)
            ListTile(
              leading: const Icon(
                Icons.place_outlined,
                color: CargoColors.muted,
              ),
              title: Text(l.adresse),
              onTap: () => Navigator.pop(context, l),
            ),
        ],
      ),
    );
  }
}
