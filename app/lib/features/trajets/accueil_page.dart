// Responsable : Dev B (Mouhamed Ali)
// Écran : Accueil — carte + fiche glissante « Chercher un trajet » / « Publier un trajet ».
// Départ / Arrivée : on écrit directement dans le champ (suggestions juste en dessous),
// ou on touche l'icône carte à droite du champ actif pour placer le repère à la main.
// Étape 1 : données fictives (lieux de démo, publication simulée). Étape 3 : Backend.instance.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/lieu.dart';
import '../profil/garde_verification.dart';
import 'itineraire.dart';
import 'mode_app.dart';
import 'recherche_lieu.dart';

export 'mode_app.dart' show ModeAccueil, modeApp;

const _centreTunis = LatLng(36.8400, 10.2000);

// Hauteurs de la fiche (fraction de l'écran) : repos, et dépliée pendant la saisie d'un lieu.
const _ficheRepos = 0.58, _ficheSaisie = 0.92;
const _animation = Duration(milliseconds: 240);

class AccueilPage extends StatefulWidget {
  const AccueilPage({
    super.key,
    this.afficherCarte = true,
    this.verifierIdentite = exigerVerification,
    this.chargerItineraire = itineraireOsrm,
    this.chercherLieux = lieuxPhoton,
    this.mode,
  });

  /// `false` dans les tests : pas de tuiles OpenStreetMap à télécharger.
  final bool afficherCarte;

  /// Garde « identité vérifiée » avant de publier (module profil, Dev A). Injectable pour les tests.
  final VerifierIdentite verifierIdentite;

  /// Calcul de la route réelle entre départ et arrivée. Injectable pour les tests.
  final ChargeurItineraire chargerItineraire;

  /// Recherche de lieux par leur nom pendant la frappe. Injectable pour les tests.
  final ChercheurLieux chercherLieux;

  /// Chercher / Publier, partagé avec la barre du bas et le Profil (par défaut : [modeApp]).
  final ValueNotifier<ModeAccueil>? mode;

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final _carte = MapController();
  final _fiche = DraggableScrollableController();
  final _prix = TextEditingController(text: '5');
  final _texteDepart = TextEditingController();
  final _texteArrivee = TextEditingController();
  final _focusDepart = FocusNode(debugLabel: 'depart');
  final _focusArrivee = FocusNode(debugLabel: 'arrivee');

  /// Texte tapé dans le champ actif, et lieux trouvés sur OpenStreetMap pour ce texte.
  String _requete = '';
  List<Lieu> _resultats = const [];
  bool _rechercheEnCours = false;
  Timer? _attenteFrappe;

  /// Numéro de la dernière recherche : une réponse plus ancienne est ignorée.
  int _demandeRecherche = 0;

  ValueNotifier<ModeAccueil> get _modePartage => widget.mode ?? modeApp;
  ModeAccueil get _mode => _modePartage.value;
  Lieu? _depart;
  Lieu? _arrivee;
  DateTime _dateHeure = _prochaineHeure();
  int _places = 3;

  Itineraire? _itineraire;
  bool _calculItineraire = false;

  /// Numéro de la dernière demande : une réponse plus ancienne est ignorée.
  int _demandeItineraire = 0;

  static DateTime _prochaineHeure() {
    final n = DateTime.now().add(const Duration(hours: 1));
    return DateTime(n.year, n.month, n.day, n.hour);
  }

  @override
  void initState() {
    super.initState();
    _focusDepart.addListener(() => _focusChange(depart: true));
    _focusArrivee.addListener(() => _focusChange(depart: false));
    _modePartage.addListener(_modeChange);
  }

  @override
  void didUpdateWidget(AccueilPage ancien) {
    super.didUpdateWidget(ancien);
    final avant = ancien.mode ?? modeApp;
    if (avant != _modePartage) {
      avant.removeListener(_modeChange);
      _modePartage.addListener(_modeChange);
    }
  }

  void _modeChange() => setState(() {});

  @override
  void dispose() {
    _modePartage.removeListener(_modeChange);
    _attenteFrappe?.cancel();
    _prix.dispose();
    _texteDepart.dispose();
    _texteArrivee.dispose();
    _focusDepart.dispose();
    _focusArrivee.dispose();
    _fiche.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- saisie des lieux

  /// Champ en cours de saisie : `true` départ, `false` arrivée, `null` aucun.
  bool? get _saisie => _focusDepart.hasFocus ? true : (_focusArrivee.hasFocus ? false : null);

  /// Lieux de démo correspondant au texte, puis lieux trouvés sur OpenStreetMap (sans doublons).
  List<Lieu> get _suggestions {
    final demo = lieuxDemoCorrespondants(_requete);
    final adresses = demo.map((l) => l.adresse).toSet();
    return [...demo, ..._resultats.where((l) => adresses.add(l.adresse))];
  }

  void _focusChange({required bool depart}) {
    if (!mounted) return;
    _arreterRecherche();
    if (!(depart ? _focusDepart : _focusArrivee).hasFocus) {
      final texte = depart ? _texteDepart : _texteArrivee;
      if (texte.text.trim().isEmpty) {
        // Champ vidé (× ou à la main) : le lieu est supprimé, avec son repère et le trajet.
        _supprimerLieu(depart: depart);
      } else {
        // Texte tapé sans choisir de suggestion : on remet le lieu déjà choisi.
        texte.text = (depart ? _depart : _arrivee)?.adresse ?? '';
      }
    }
    setState(() {
      _requete = '';
      _resultats = const [];
    });
    _deplierFiche(_saisie != null);
  }

  void _arreterRecherche() {
    _attenteFrappe?.cancel();
    _demandeRecherche++;
    _rechercheEnCours = false;
  }

  /// Déplie la fiche pendant la saisie (place pour les suggestions), la replie ensuite.
  void _deplierFiche(bool saisie) {
    if (!_fiche.isAttached) return;
    final taille = _fiche.size;
    if (saisie ? taille >= _ficheSaisie - 0.01 : taille <= _ficheRepos + 0.01) return;
    _fiche.animateTo(
      saisie ? _ficheSaisie : _ficheRepos,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  /// Texte tapé : suggestions de démo tout de suite, OpenStreetMap après une courte pause.
  void _frappe(String texte) {
    _arreterRecherche();
    final demande = _demandeRecherche;
    final chercher = texte.trim().length >= longueurMinRecherche;
    setState(() {
      _requete = texte;
      _rechercheEnCours = chercher;
      if (!chercher) _resultats = const [];
    });
    if (!chercher) return;
    _attenteFrappe = Timer(const Duration(milliseconds: 350), () async {
      List<Lieu> lieux;
      try {
        lieux = await widget.chercherLieux(texte);
      } catch (_) {
        lieux = const [];
      }
      if (!mounted || demande != _demandeRecherche) return;
      setState(() {
        _resultats = lieux;
        _rechercheEnCours = false;
      });
    });
  }

  /// × : vide le champ et supprime le lieu choisi (le curseur reste pour en écrire un autre).
  void _effacer({required bool depart}) {
    (depart ? _texteDepart : _texteArrivee).clear();
    _supprimerLieu(depart: depart);
    _frappe('');
  }

  void _supprimerLieu({required bool depart}) {
    if ((depart ? _depart : _arrivee) == null) return;
    setState(() => depart ? _depart = null : _arrivee = null);
    _cadrerCarte();
    _calculerItineraire(); // départ ou arrivée manquant : plus de trajet affiché
  }

  /// « Suivant » / « OK » du clavier : prend la première suggestion.
  void _valider({required bool depart}) {
    final suggestions = _suggestions;
    if (_requete.trim().isEmpty || suggestions.isEmpty) return;
    _choisirLieu(suggestions.first, depart: depart);
  }

  void _fermerSaisie() {
    _focusDepart.unfocus();
    _focusArrivee.unfocus();
  }

  void _choisirLieu(Lieu lieu, {required bool depart}) {
    _arreterRecherche();
    setState(() => depart ? _depart = lieu : _arrivee = lieu);
    (depart ? _texteDepart : _texteArrivee).text = lieu.adresse;
    // Comme une appli GPS : après le départ, on enchaîne sur l'arrivée si elle manque.
    final suivant = depart ? (_arrivee == null ? _focusArrivee : null) : (_depart == null ? _focusDepart : null);
    if (suivant != null) {
      suivant.requestFocus();
    } else {
      _fermerSaisie();
    }
    _cadrerCarte();
    _calculerItineraire();
  }

  /// Icône carte : placer le repère à la main, le nom réel revient dans le champ.
  Future<void> _choisirSurLaCarte({required bool depart}) async {
    _fermerSaisie();
    final lieu = await context.push<Lieu>(depart ? Routes.carte : '${Routes.carte}?pour=arrivee');
    if (!mounted || lieu == null) return;
    _choisirLieu(lieu, depart: depart);
  }

  // ---------------------------------------------------------------- actions

  /// Calcule la route réelle dès que départ et arrivée sont connus.
  Future<void> _calculerItineraire() async {
    final depart = _depart, arrivee = _arrivee;
    final demande = ++_demandeItineraire;
    final complet = depart != null && arrivee != null;
    setState(() {
      _itineraire = null;
      _calculItineraire = complet;
    });
    if (!complet) return;

    Itineraire? resultat;
    try {
      resultat = await widget.chargerItineraire(depart, arrivee);
    } catch (_) {
      resultat = null;
    }
    if (!mounted || demande != _demandeItineraire) return;
    setState(() {
      _itineraire = resultat;
      _calculItineraire = false;
    });
    _cadrerCarte();
  }

  void _cadrerCarte() {
    if (!widget.afficherCarte) return;
    final points = _itineraire?.points ?? [_depart, _arrivee].whereType<Lieu>().map(_latLng).toList();
    if (points.length >= 2) {
      _carte.fitCamera(CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.fromLTRB(48, 96, 48, 420),
      ));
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
    final heure = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_dateHeure));
    if (!mounted || heure == null) return;
    setState(() => _dateHeure = DateTime(date.year, date.month, date.day, heure.hour, heure.minute));
  }

  bool _lieuxValides() {
    if (_depart != null && _arrivee != null) return true;
    _message(tr('Choisissez un départ et une arrivée.'));
    return false;
  }

  void _chercher() {
    if (!_lieuxValides()) return;
    // TODO(Dev B, étape 3) : transmettre départ / arrivée à Offres → Backend.instance.rechercherTrajets.
    context.go('${Routes.offres}?filtre=monTrajet');
  }

  Future<void> _publier() async {
    if (!_lieuxValides()) return;
    final prix = double.tryParse(_prix.text.replaceAll(',', '.'));
    if (prix == null || prix < 0) {
      _message(tr('Indiquez un prix valide.'));
      return;
    }
    // 1re publication : CIN + permis obligatoires (fenêtre puis écran Vérification).
    if (!await widget.verifierIdentite(context) || !mounted) return;
    // TODO(Dev B, étape 3) : Backend.instance.publierTrajet(...).
    _message(tr('Trajet publié : {depart} → {arrivee} (démo)', {'depart': _depart!.adresse, 'arrivee': _arrivee!.adresse}));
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
      body: Stack(children: [
        Positioned.fill(child: widget.afficherCarte ? _buildCarte() : const ColoredBox(color: CargoColors.surface2)),
        DraggableScrollableSheet(
          controller: _fiche,
          initialChildSize: _ficheRepos,
          minChildSize: 0.25,
          maxChildSize: _ficheSaisie,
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
      ]),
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
        if (_depart != null && _arrivee != null) PolylineLayer(polylines: [_trace()]),
        MarkerLayer(markers: [
          if (_depart != null) _repere(_depart!, CargoColors.go),
          if (_arrivee != null) _repere(_arrivee!, CargoColors.blue),
        ]),
        const SimpleAttributionWidget(source: Text('OpenStreetMap')),
      ],
    );
  }

  /// Route réelle (trait plein bordé, comme une appli GPS) ; sinon, pointillés à vol d'oiseau
  /// pendant le calcul ou si aucune route n'est disponible.
  Polyline _trace() {
    final it = _itineraire;
    if (it != null) {
      return Polyline(
        points: it.points,
        color: CargoColors.go,
        strokeWidth: 6,
        borderColor: CargoColors.goDark,
        borderStrokeWidth: 2,
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      );
    }
    return Polyline(
      points: [_latLng(_depart!), _latLng(_arrivee!)],
      color: CargoColors.go.withValues(alpha: 0.7),
      strokeWidth: 4,
      pattern: const StrokePattern.dotted(),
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
          decoration: BoxDecoration(color: CargoColors.line, borderRadius: BorderRadius.circular(2)),
        ),
      ),
      const SizedBox(height: 16),
      Text(publier ? tr('Proposez un trajet') : tr('Où allez-vous ?'), style: CargoTheme.display(22)),
      const SizedBox(height: 16),
      SegmentedButton<ModeAccueil>(
        segments: [
          ButtonSegment(value: ModeAccueil.chercher, icon: Icon(Icons.search), label: Text(tr('Chercher'))),
          ButtonSegment(value: ModeAccueil.publier, icon: Icon(Icons.add_road), label: Text(tr('Publier'))),
        ],
        selected: {_mode},
        showSelectedIcon: false,
        // La barre du bas et le Profil suivent ce choix (voir mode_app.dart).
        onSelectionChanged: (s) => _modePartage.value = s.first,
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: CargoColors.go,
          selectedForegroundColor: CargoColors.goDark,
          foregroundColor: CargoColors.text2,
          side: const BorderSide(color: CargoColors.line),
        ),
      ),
      const SizedBox(height: 20),
      // Toucher hors de ce bloc (carte, bouton…) ferme la saisie ; les suggestions en font partie.
      TextFieldTapRegion(
        child: Column(children: [
          _champ(depart: true),
          const SizedBox(height: 10),
          _champ(depart: false),
          _Suggestions(
            ouvert: _saisie != null,
            requete: _requete,
            lieux: _suggestions,
            rechercheEnCours: _rechercheEnCours,
            onChoisir: (l) => _choisirLieu(l, depart: _saisie ?? true),
          ),
        ]),
      ),
      if (_depart != null && _arrivee != null) ...[
        const SizedBox(height: 10),
        _ResumeItineraire(
          key: const Key('resume-itineraire'),
          enCours: _calculItineraire,
          itineraire: _itineraire,
        ),
      ],
      const SizedBox(height: 10),
      _Tuile(
        icone: Icons.schedule,
        couleurIcone: CargoColors.amber,
        label: publier ? tr('Départ le') : tr('Partir vers'),
        valeur: _formatDateHeure(_dateHeure),
        onTap: _choisirDateHeure,
      ),
      if (publier) ...[
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _buildPlaces()),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const Key('champ-prix'),
              controller: _prix,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: tr('Prix / place'), suffixText: tr('DT')),
            ),
          ),
        ]),
      ],
      const SizedBox(height: 20),
      CargoButton(
        label: publier ? tr('Publier le trajet') : tr('Chercher un trajet'),
        onPressed: publier ? _publier : _chercher,
      ),
    ];
  }

  Widget _champ({required bool depart}) {
    final texte = depart ? _texteDepart : _texteArrivee;
    return _ChampSaisie(
      key: Key(depart ? 'champ-depart' : 'champ-arrivee'),
      label: depart ? tr('Départ') : tr('Arrivée'),
      icone: depart ? Icons.emoji_people : Icons.flag,
      couleur: depart ? CargoColors.go : CargoColors.blue,
      controller: texte,
      focusNode: depart ? _focusDepart : _focusArrivee,
      actif: _saisie == depart,
      action: depart ? TextInputAction.next : TextInputAction.done,
      onChanged: _frappe,
      onSubmitted: () => _valider(depart: depart),
      onEffacer: () => _effacer(depart: depart),
      onCarte: () => _choisirSurLaCarte(depart: depart),
      onTapOutside: _fermerSaisie,
    );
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
      child: Row(children: [
        IconButton(
          tooltip: tr('Moins de places'),
          onPressed: _places > 1 ? () => setState(() => _places--) : null,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Text(_places > 1 ? tr('{n} places', {'n': _places}) : tr('{n} place', {'n': _places}),
              key: const Key('nb-places'), textAlign: TextAlign.center),
        ),
        IconButton(
          tooltip: tr('Plus de places'),
          onPressed: _places < 8 ? () => setState(() => _places++) : null,
          icon: const Icon(Icons.add),
        ),
      ]),
    );
  }
}

LatLng _latLng(Lieu l) => LatLng(l.latitude, l.longitude);

String _formatDateHeure(DateTime d) {
  String deux(int n) => n.toString().padLeft(2, '0');
  final auj = DateTime.now();
  final demain = auj.add(const Duration(days: 1));
  bool memeJour(DateTime a) => a.year == d.year && a.month == d.month && a.day == d.day;
  final jour = memeJour(auj)
      ? tr("Aujourd'hui")
      : memeJour(demain)
          ? tr('Demain')
          : '${deux(d.day)}/${deux(d.month)}';
  return '$jour · ${deux(d.hour)}:${deux(d.minute)}';
}

/// Distance et durée par la route, ou état du calcul.
class _ResumeItineraire extends StatelessWidget {
  const _ResumeItineraire({super.key, required this.enCours, required this.itineraire});
  final bool enCours;
  final Itineraire? itineraire;

  @override
  Widget build(BuildContext context) {
    final it = enCours ? null : itineraire;
    final Widget icone;
    final String texte;
    if (enCours) {
      icone = const SizedBox.square(
        dimension: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: CargoColors.go),
      );
      texte = tr("Calcul de l'itinéraire…");
    } else if (it != null) {
      icone = const Icon(Icons.directions_car, color: CargoColors.go, size: 20);
      texte = it.resume;
    } else {
      icone = const Icon(Icons.info_outline, color: CargoColors.muted, size: 20);
      texte = tr("Itinéraire routier indisponible — tracé à vol d'oiseau");
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: CargoColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: it != null ? CargoColors.go.withValues(alpha: 0.4) : CargoColors.line),
      ),
      child: Row(children: [
        icone,
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            texte,
            style: TextStyle(
              color: it != null ? CargoColors.text : CargoColors.muted,
              fontSize: 15,
              fontWeight: it != null ? FontWeight.w600 : null,
            ),
          ),
        ),
        if (it != null) Text(tr('par la route'), style: TextStyle(color: CargoColors.muted, fontSize: 12)),
      ]),
    );
  }
}

/// Champ « Départ » / « Arrivée » où l'on écrit directement.
/// Au repos : icône du champ ; en saisie : loupe, bordure verte et icône carte à droite.
class _ChampSaisie extends StatelessWidget {
  const _ChampSaisie({
    super.key,
    required this.label,
    required this.icone,
    required this.couleur,
    required this.controller,
    required this.focusNode,
    required this.actif,
    required this.action,
    required this.onChanged,
    required this.onSubmitted,
    required this.onEffacer,
    required this.onCarte,
    required this.onTapOutside,
  });
  final String label;
  final IconData icone;
  final Color couleur;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool actif;
  final TextInputAction action;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onEffacer;
  final VoidCallback onCarte;
  final VoidCallback onTapOutside;

  static Widget _apparition(Widget child, Animation<double> a) =>
      FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: 0.6, end: 1.0).animate(a), child: child));

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: _animation,
      curve: Curves.easeOutCubic,
      height: 64,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(
        color: actif ? CargoColors.surface : CargoColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: actif ? CargoColors.go : CargoColors.line, width: actif ? 2 : 1),
        boxShadow: [
          BoxShadow(color: CargoColors.go.withValues(alpha: actif ? 0.16 : 0), blurRadius: 18, spreadRadius: 1),
        ],
      ),
      child: Row(children: [
        SizedBox(
          width: 24,
          child: AnimatedSwitcher(
            duration: _animation,
            transitionBuilder: _apparition,
            child: actif
                ? const Icon(Icons.search, key: ValueKey('loupe'), color: CargoColors.text, size: 24)
                : Icon(icone, key: const ValueKey('repos'), color: couleur, size: 22),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: action,
            textCapitalization: TextCapitalization.sentences,
            autocorrect: false,
            maxLines: 1,
            cursorColor: CargoColors.go,
            style: const TextStyle(fontSize: 16, color: CargoColors.text),
            onChanged: onChanged,
            onSubmitted: (_) => onSubmitted(),
            onEditingComplete: () {}, // le choix du lieu décide où va le curseur
            onTapOutside: (_) => onTapOutside(),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: const TextStyle(color: CargoColors.muted, fontSize: 16),
              floatingLabelStyle: TextStyle(color: actif ? CargoColors.go : CargoColors.muted, fontSize: 13),
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        AnimatedSize(
          duration: _animation,
          curve: Curves.easeOutCubic,
          child: AnimatedSwitcher(
            duration: _animation,
            transitionBuilder: _apparition,
            child: actif
                ? Row(key: const ValueKey('outils'), mainAxisSize: MainAxisSize.min, children: [
                    if (controller.text.isNotEmpty) ...[
                      const SizedBox(width: 4), // écart avec le texte : on ne touche pas le texte par erreur
                      // Zone de toucher de 48 × 48 (taille minimale recommandée pour un doigt).
                      IconButton(
                        tooltip: tr('Effacer'),
                        visualDensity: VisualDensity.standard,
                        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                        onPressed: onEffacer,
                        icon: const Icon(Icons.close, color: CargoColors.text2, size: 22),
                      ),
                    ],
                    _BoutonCarte(couleur: couleur, onTap: onCarte),
                  ])
                : const SizedBox.shrink(key: ValueKey('vide')),
          ),
        ),
      ]),
    );
  }
}

/// Petite vignette « carte + repère » : choisir le lieu à la main sur la carte.
class _BoutonCarte extends StatelessWidget {
  const _BoutonCarte({required this.couleur, required this.onTap});
  final Color couleur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tr('Choisir sur la carte'),
      child: Material(
        color: CargoColors.surface2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: CargoColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 46,
            child: Stack(alignment: Alignment.center, children: [
              const Icon(Icons.map, color: CargoColors.line, size: 34),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Icon(Icons.location_on, color: couleur, size: 24),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Suggestions sous les champs : s'ouvrent en glissant pendant la saisie.
class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.ouvert,
    required this.requete,
    required this.lieux,
    required this.rechercheEnCours,
    required this.onChoisir,
  });
  final bool ouvert;
  final String requete;
  final List<Lieu> lieux;
  final bool rechercheEnCours;
  final ValueChanged<Lieu> onChoisir;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !ouvert
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                key: const Key('suggestions-lieux'),
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: CargoColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CargoColors.line),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (requete.trim().isEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(tr('Lieux proposés'), style: TextStyle(color: CargoColors.muted, fontSize: 12)),
                    ),
                  for (final (i, lieu) in lieux.indexed)
                    _LigneSuggestion(
                      key: Key('suggestion-${lieu.adresse}'),
                      lieu: lieu,
                      rang: i,
                      onTap: () => onChoisir(lieu),
                    ),
                  if (rechercheEnCours)
                    _LigneInfo(
                      icone: SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: CargoColors.go),
                      ),
                      texte: tr('Recherche sur OpenStreetMap…'),
                    )
                  else if (lieux.isEmpty)
                    _LigneInfo(
                      icone: Icon(Icons.map_outlined, color: CargoColors.muted, size: 20),
                      texte: tr("Aucun lieu trouvé — touchez l'icône carte pour le placer vous-même."),
                    ),
                ]),
              ),
            ),
    );
  }
}

/// Une suggestion : nom en gras, quartier / ville en dessous. Apparaît en glissant vers le haut.
class _LigneSuggestion extends StatelessWidget {
  const _LigneSuggestion({super.key, required this.lieu, required this.rang, required this.onTap});
  final Lieu lieu;
  final int rang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final virgule = lieu.adresse.indexOf(', ');
    final nom = virgule < 0 ? lieu.adresse : lieu.adresse.substring(0, virgule);
    final zone = virgule < 0 ? null : lieu.adresse.substring(virgule + 2);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 180 + 35 * rang.clamp(0, 8)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(color: CargoColors.surface2, shape: BoxShape.circle),
              child: const Icon(Icons.place_outlined, color: CargoColors.text2, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: CargoColors.text, fontSize: 15, fontWeight: FontWeight.w600)),
                if (zone != null)
                  Text(zone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: CargoColors.muted, fontSize: 13)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _LigneInfo extends StatelessWidget {
  const _LigneInfo({required this.icone, required this.texte});
  final Widget icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        SizedBox(width: 36, child: Center(child: icone)),
        const SizedBox(width: 14),
        Expanded(child: Text(texte, style: const TextStyle(color: CargoColors.muted, fontSize: 14))),
      ]),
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
  });
  final IconData icone;
  final Color couleurIcone;
  final String label;
  final String? valeur;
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
          child: Row(children: [
            Icon(icone, color: couleurIcone, size: icone == Icons.circle ? 12 : 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: CargoColors.muted, fontSize: 12)),
                  Text(
                    valeur ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      color: valeur == null ? CargoColors.muted : CargoColors.text,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: CargoColors.muted),
          ]),
        ),
      ),
    );
  }
}
