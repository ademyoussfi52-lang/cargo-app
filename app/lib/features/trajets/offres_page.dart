// Responsable : Dev B (Mouhamed Ali)
// Écran : Offres de trajet — sélecteur « Toutes » / « Pour mon trajet ».
// Toucher une offre → aperçu du trajet et du conducteur (apercu_offre.dart),
// puis « Demander une place » → fenêtre « Mode de paiement » de Dev C.
// Étape 1 : offres et recherche fictives.
// Étape 3 : Backend.instance.listerOffres() / rechercherTrajets(depart, arrivee).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../core/widgets/symbole_cargo.dart';
import '../../models/models.dart';
import 'apercu_offre.dart';
import 'itineraire.dart';
import '../../core/widgets/verre_liquide.dart';

/// Trajet recherché en attendant que l'Accueil le transmette (étape 3).
const rechercheDemo = (
  depart: Lieu(adresse: 'Ariana Centre', latitude: 36.8625, longitude: 10.1956),
  arrivee: Lieu(
    adresse: "SUP'COM, Ariana",
    latitude: 36.8920,
    longitude: 10.1875,
  ),
);

/// Distance maximale (m) entre les points du trajet recherché et ceux d'une offre.
const rayonCompatibleMetres = 3000;

/// Offres fictives (étape 1), à partir de l'heure actuelle.
final List<Trajet> offresDemo = _creerOffresDemo();

List<Trajet> _creerOffresDemo() {
  final n = DateTime.now();
  final base = DateTime(
    n.year,
    n.month,
    n.day,
    n.hour,
  ).add(const Duration(hours: 1));
  Trajet t(
    String id,
    String nom,
    double note,
    int nbAvis,
    Lieu depart,
    Lieu arrivee,
    int minutes,
    int places,
    double prix,
  ) => Trajet(
    id: id,
    conducteurId: 'conducteur-$id',
    conducteurNom: nom,
    conducteurNote: note,
    conducteurNbAvis: nbAvis,
    depart: depart,
    arrivee: arrivee,
    dateHeure: base.add(Duration(minutes: minutes)),
    placesLibres: places,
    prixParPlace: prix,
    statut: StatutTrajet.publie,
  );

  const supcom = Lieu(
    adresse: "SUP'COM, Ariana",
    latitude: 36.8920,
    longitude: 10.1875,
  );
  const arianaCentre = Lieu(
    adresse: 'Ariana Centre',
    latitude: 36.8625,
    longitude: 10.1956,
  );
  return [
    t('demo-1', 'Sami Trabelsi', 4.8, 32, arianaCentre, supcom, 0, 3, 3),
    t(
      'demo-2',
      'Ines Ben Salah',
      4.6,
      18,
      const Lieu(
        adresse: 'Ariana Soghra',
        latitude: 36.8770,
        longitude: 10.1890,
      ),
      supcom,
      30,
      2,
      2,
    ),
    t(
      'demo-3',
      'Youssef Haddad',
      4.9,
      51,
      const Lieu(
        adresse: 'Tunis, Place Barcelone',
        latitude: 36.7955,
        longitude: 10.1806,
      ),
      const Lieu(adresse: 'La Marsa', latitude: 36.8782, longitude: 10.3247),
      45,
      4,
      5,
    ),
    t(
      'demo-4',
      'Amira Gharbi',
      4.3,
      7,
      const Lieu(
        adresse: 'Les Berges du Lac 2',
        latitude: 36.8441,
        longitude: 10.2752,
      ),
      supcom,
      90,
      1,
      6,
    ),
    t(
      'demo-5',
      'Karim Jaziri',
      4.7,
      24,
      arianaCentre,
      const Lieu(adresse: 'El Manar', latitude: 36.8380, longitude: 10.1520),
      120,
      3,
      4,
    ),
  ];
}

/// Une offre convient si son départ et son arrivée sont proches de ceux recherchés.
bool offreCompatible(
  Trajet offre, {
  required Lieu depart,
  required Lieu arrivee,
}) {
  const distance = Distance();
  LatLng p(Lieu l) => LatLng(l.latitude, l.longitude);
  return distance(p(offre.depart), p(depart)) <= rayonCompatibleMetres &&
      distance(p(offre.arrivee), p(arrivee)) <= rayonCompatibleMetres;
}

class OffresPage extends StatelessWidget {
  const OffresPage({
    super.key,
    this.pourMonTrajet = false,
    this.offres,
    this.afficherCarte = true,
    this.chargerItineraire = itineraireOsrm,
  });
  final bool pourMonTrajet;

  /// Offres à afficher (par défaut : [offresDemo]). Sert aussi aux tests.
  final List<Trajet>? offres;

  /// Mini-carte et itinéraire de l'aperçu (désactivables dans les tests).
  final bool afficherCarte;
  final ChargeurItineraire chargerItineraire;

  @override
  Widget build(BuildContext context) {
    final toutes = [...(offres ?? offresDemo)]
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));
    final liste = pourMonTrajet
        ? toutes
              .where(
                (o) => offreCompatible(
                  o,
                  depart: rechercheDemo.depart,
                  arrivee: rechercheDemo.arrivee,
                ),
              )
              .toList()
        : toutes;

    return Scaffold(
      body: SafeArea(
        bottom: false, // la liste passe sous la barre du bas
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('Offres de trajet'), style: CargoTheme.display(22)),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(tr('Toutes'))),
                  ButtonSegment(
                    value: true,
                    label: Text(tr('Pour mon trajet')),
                  ),
                ],
                selected: {pourMonTrajet},
                showSelectedIcon: false,
                onSelectionChanged: (s) => context.go(
                  s.first ? '${Routes.offres}?filtre=monTrajet' : Routes.offres,
                ),
              ),
              if (pourMonTrajet) ...[
                const SizedBox(height: 12),
                const _RechercheResume(),
              ],
              const SizedBox(height: 12),
              Text(
                liste.length > 1
                    ? tr('{n} offres', {'n': liste.length})
                    : tr('{n} offre', {'n': liste.length}),
                key: const Key('nb-offres'),
                style: const TextStyle(color: CargoColors.muted),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: liste.isEmpty
                    ? _AucuneOffre(pourMonTrajet: pourMonTrajet)
                    : ListView.separated(
                        padding: EdgeInsets.only(
                          bottom: 24 + MediaQuery.paddingOf(context).bottom,
                        ),
                        itemCount: liste.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => Builder(
                          builder: (carte) => OfferCard(
                            trajet: liste[i],
                            onTap: () {
                              // L'aperçu jaillit du centre de l'offre touchée.
                              final box =
                                  carte.findRenderObject() as RenderBox?;
                              showApercuOffre(
                                context,
                                liste[i],
                                origine: box?.localToGlobal(
                                  box.size.center(Offset.zero),
                                ),
                                afficherCarte: afficherCarte,
                                chargerItineraire: chargerItineraire,
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rappel du trajet recherché + lien pour le modifier.
class _RechercheResume extends StatelessWidget {
  const _RechercheResume();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: VerreCouleurs.champ,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VerreCouleurs.bord),
      ),
      child: Row(
        children: [
          const Icon(Icons.route, color: CargoColors.go, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${rechercheDemo.depart.adresse} → ${rechercheDemo.arrivee.adresse}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: () => context.go(Routes.accueil),
            child: Text(tr('Modifier')),
          ),
        ],
      ),
    );
  }
}

class _AucuneOffre extends StatelessWidget {
  const _AucuneOffre({required this.pourMonTrajet});
  final bool pourMonTrajet;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Symbole CarGo en grand et discret (logo « C en virage »).
          const SymboleCargo(taille: 120, opacite: 0.25),
          const SizedBox(height: 16),
          Text(
            pourMonTrajet
                ? tr('Aucune offre pour votre trajet')
                : tr('Aucune offre pour le moment'),
            style: CargoTheme.display(16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            tr('Essayez une autre heure ou un autre point de départ.'),
            style: TextStyle(color: CargoColors.muted),
            textAlign: TextAlign.center,
          ),
          if (pourMonTrajet) ...[
            const SizedBox(height: 20),
            CargoButton(
              label: tr('Modifier la recherche'),
              outlined: true,
              onPressed: () => context.go(Routes.accueil),
            ),
          ],
        ],
      ),
    );
  }
}
