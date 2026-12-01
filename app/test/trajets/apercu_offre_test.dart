import 'package:cargo/features/trajets/apercu_offre.dart';
import 'package:cargo/features/trajets/itineraire.dart';
import 'package:cargo/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

Trajet _trajet({int places = 3}) => Trajet(
  id: 't1',
  conducteurId: 'c1',
  conducteurNom: 'Sami Trabelsi',
  conducteurNote: 4.8,
  conducteurNbAvis: 32,
  depart: const Lieu(
    adresse: 'Ariana Centre',
    latitude: 36.86,
    longitude: 10.19,
  ),
  arrivee: const Lieu(
    adresse: "SUP'COM, Ariana",
    latitude: 36.89,
    longitude: 10.18,
  ),
  dateHeure: DateTime(2026, 12, 1, 7, 5),
  placesLibres: places,
  prixParPlace: 3,
  statut: StatutTrajet.publie,
);

Future<void> monterApercu(
  WidgetTester tester, {
  Trajet? trajet,
  ChargeurItineraire? itineraire,
  VoidCallback? onVoirProfil,
  VoidCallback? onDemander,
}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(
        body: ApercuOffre(
          trajet: trajet ?? _trajet(),
          afficherCarte: false,
          chargerItineraire: itineraire ?? (_, _) async => null,
          onVoirProfil: onVoirProfil ?? () {},
          onDemander: onDemander ?? () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Affiche le conducteur, sa note et le trajet', (tester) async {
    await monterApercu(tester);

    expect(find.text('Sami Trabelsi'), findsOneWidget);
    expect(find.text('★ 4,8 · 32 avis'), findsOneWidget);
    expect(find.text("Ariana Centre → SUP'COM, Ariana"), findsOneWidget);
    expect(find.text('07:05'), findsOneWidget);
    expect(find.text('3 places libres'), findsOneWidget);
    expect(find.text('3 DT / place'), findsOneWidget);
  });

  testWidgets('« 1 place libre » au singulier', (tester) async {
    await monterApercu(tester, trajet: _trajet(places: 1));

    expect(find.text('1 place libre'), findsOneWidget);
  });

  testWidgets("Affiche la distance et la durée de l'itinéraire", (
    tester,
  ) async {
    await monterApercu(
      tester,
      itineraire: (_, _) async => const Itineraire(
        points: [LatLng(36.86, 10.19), LatLng(36.89, 10.18)],
        distanceMetres: 4200,
        dureeSecondes: 600,
      ),
    );

    expect(find.text('4,2 km · 10 min'), findsOneWidget);
  });

  test('jourTexte : « Aujourd\'hui », « Demain », sinon la date', () {
    final n = DateTime(2026, 12, 1, 22);
    expect(jourTexte(DateTime(2026, 12, 1, 7), maintenant: n), "Aujourd'hui");
    expect(jourTexte(DateTime(2026, 12, 2, 0, 30), maintenant: n), 'Demain');
    expect(jourTexte(DateTime(2026, 12, 5, 9), maintenant: n), '05/12');
  });

  testWidgets('Les deux boutons appellent leur action', (tester) async {
    var profil = 0, demande = 0;
    await monterApercu(
      tester,
      onVoirProfil: () => profil++,
      onDemander: () => demande++,
    );

    await tester.tap(find.text('Voir le profil'));
    await tester.tap(find.text('Demander une place'));

    expect(profil, 1);
    expect(demande, 1);
  });
}
