// Responsable : Dev B (Mouhamed Ali)
// Aperçu d'une offre, qui monte du bas quand le passager touche une offre :
// le trajet (mini-carte, itinéraire, heure, places, prix) et le conducteur (note, lien vers son profil).
// Le paiement (Dev C) n'arrive qu'avec « Demander une place ».
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/models.dart';
import '../demandes/format.dart' show heure;
import '../demandes/mode_paiement_sheet.dart';
import 'itineraire.dart';

enum _Choix { profil, demander }

/// Ouvre l'aperçu. « Voir le profil » ouvre le profil du conducteur, puis revient à l'aperçu ;
/// « Demander une place » ouvre la fenêtre « Mode de paiement ».
Future<void> showApercuOffre(
  BuildContext context,
  Trajet trajet, {
  bool afficherCarte = true,
  ChargeurItineraire chargerItineraire = itineraireOsrm,
}) async {
  final choix = await showModalBottomSheet<_Choix>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: CargoColors.surface,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 380),
      reverseDuration: Duration(milliseconds: 240),
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    builder: (ctx) => ApercuOffre(
      trajet: trajet,
      afficherCarte: afficherCarte,
      chargerItineraire: chargerItineraire,
      onVoirProfil: () => Navigator.pop(ctx, _Choix.profil),
      onDemander: () => Navigator.pop(ctx, _Choix.demander),
    ),
  );
  if (!context.mounted) return;
  switch (choix) {
    case _Choix.profil:
      await context.push('/conducteur/${trajet.conducteurId}');
      if (context.mounted) {
        await showApercuOffre(
          context,
          trajet,
          afficherCarte: afficherCarte,
          chargerItineraire: chargerItineraire,
        );
      }
    case _Choix.demander:
      await showModePaiementSheet(context, trajet);
    case null:
      break;
  }
}

/// « Aujourd'hui », « Demain », sinon « 03/12 ».
String jourTexte(DateTime d, {DateTime? maintenant}) {
  final n = maintenant ?? DateTime.now();
  final ecart = DateTime(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime(n.year, n.month, n.day)).inDays;
  if (ecart == 0) return "Aujourd'hui";
  if (ecart == 1) return 'Demain';
  return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
}

class ApercuOffre extends StatefulWidget {
  const ApercuOffre({
    super.key,
    required this.trajet,
    required this.onVoirProfil,
    required this.onDemander,
    this.afficherCarte = true,
    this.chargerItineraire = itineraireOsrm,
  });

  final Trajet trajet;
  final VoidCallback onVoirProfil;
  final VoidCallback onDemander;

  /// `false` dans les tests : pas de tuiles OpenStreetMap à télécharger.
  final bool afficherCarte;
  final ChargeurItineraire chargerItineraire;

  @override
  State<ApercuOffre> createState() => _ApercuOffreState();
}

class _ApercuOffreState extends State<ApercuOffre> {
  Itineraire? _itineraire;

  @override
  void initState() {
    super.initState();
    widget.chargerItineraire(widget.trajet.depart, widget.trajet.arrivee).then((
      it,
    ) {
      if (mounted && it != null) setState(() => _itineraire = it);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.trajet;
    final places = t.placesLibres;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Conducteur(trajet: t, onVoirProfil: widget.onVoirProfil),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 170,
                child: widget.afficherCarte
                    ? _MiniCarte(trajet: t, itineraire: _itineraire)
                    : const ColoredBox(color: CargoColors.surface2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${t.depart.adresse} → ${t.arrivee.adresse}',
              style: CargoTheme.display(17),
            ),
            if (_itineraire != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.route, size: 16, color: CargoColors.go),
                  const SizedBox(width: 6),
                  Text(
                    _itineraire!.resume,
                    style: const TextStyle(color: CargoColors.text2),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Puce(icone: Icons.event, texte: jourTexte(t.dateHeure)),
                _Puce(
                  icone: Icons.event_seat_outlined,
                  texte: places > 1
                      ? '$places places libres'
                      : '$places place libre',
                ),
                _Puce(
                  icone: Icons.payments_outlined,
                  texte: '${t.prixParPlace.toStringAsFixed(0)} DT / place',
                ),
              ],
            ),
            const SizedBox(height: 22),
            CargoButton(
              label: 'Demander une place',
              onPressed: widget.onDemander,
            ),
          ],
        ),
      ),
    );
  }
}

class _Conducteur extends StatelessWidget {
  const _Conducteur({required this.trajet, required this.onVoirProfil});
  final Trajet trajet;
  final VoidCallback onVoirProfil;

  @override
  Widget build(BuildContext context) {
    final t = trajet;
    final note = t.conducteurNbAvis == 0
        ? 'Nouveau conducteur'
        : '★ ${t.conducteurNote.toStringAsFixed(1).replaceAll('.', ',')} · ${t.conducteurNbAvis} avis';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: CargoColors.go,
              child: Text(
                t.conducteurInitiales,
                style: const TextStyle(
                  color: CargoColors.goDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.conducteurNom,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    note,
                    style: const TextStyle(color: CargoColors.go, fontSize: 14),
                  ),
                ],
              ),
            ),
            Text(heure(t.dateHeure), style: CargoTheme.display(22)),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onVoirProfil,
            style: TextButton.styleFrom(
              foregroundColor: CargoColors.go,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
            ),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.chevron_right),
            label: const Text(
              'Voir le profil',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _Puce extends StatelessWidget {
  const _Puce({required this.icone, required this.texte});
  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CargoColors.surface2,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: CargoColors.text2),
          const SizedBox(width: 6),
          Text(texte, style: const TextStyle(color: CargoColors.text2)),
        ],
      ),
    );
  }
}

/// Carte fixe (non déplaçable) cadrée sur le trajet, avec la route réelle dès qu'elle est connue.
class _MiniCarte extends StatelessWidget {
  const _MiniCarte({required this.trajet, required this.itineraire});
  final Trajet trajet;
  final Itineraire? itineraire;

  @override
  Widget build(BuildContext context) {
    LatLng p(Lieu l) => LatLng(l.latitude, l.longitude);
    final depart = p(trajet.depart), arrivee = p(trajet.arrivee);
    final points = itineraire?.points ?? [depart, arrivee];
    return FlutterMap(
      // Nouvelle clé quand la route arrive : la carte se recadre dessus.
      key: ValueKey(itineraire != null),
      options: MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.all(36),
        ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'tn.supcom.cargo.cargo',
        ),
        PolylineLayer(
          polylines: [
            itineraire != null
                ? Polyline(
                    points: points,
                    color: CargoColors.go,
                    strokeWidth: 5,
                    borderColor: CargoColors.goDark,
                    borderStrokeWidth: 2,
                    strokeCap: StrokeCap.round,
                    strokeJoin: StrokeJoin.round,
                  )
                : Polyline(
                    points: points,
                    color: CargoColors.go.withValues(alpha: 0.7),
                    strokeWidth: 4,
                    pattern: const StrokePattern.dotted(),
                  ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (final (point, couleur) in [
              (depart, CargoColors.go),
              (arrivee, CargoColors.blue),
            ])
              Marker(
                point: point,
                width: 34,
                height: 34,
                alignment: Alignment.topCenter,
                child: Icon(Icons.location_on, color: couleur, size: 34),
              ),
          ],
        ),
      ],
    );
  }
}
