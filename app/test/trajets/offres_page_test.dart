import 'package:cargo/core/widgets/symbole_cargo.dart';
import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/core/widgets/cargo_widgets.dart';
import 'package:cargo/features/trajets/offres_page.dart';
import 'package:cargo/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Monte la page Offres derrière un vrai routeur (le sélecteur change l'adresse).
Future<void> monterOffres(
  WidgetTester tester, {
  bool pourMonTrajet = false,
  List<Trajet>? offres,
}) async {
  // Grand écran : la police de test (carrés) rend les cartes très hautes,
  // et la liste ne construit que les cartes visibles.
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: pourMonTrajet
        ? '${Routes.offres}?filtre=monTrajet'
        : Routes.offres,
    routes: [
      GoRoute(
        path: Routes.offres,
        builder: (_, s) => OffresPage(
          pourMonTrajet: s.uri.queryParameters['filtre'] == 'monTrajet',
          offres: offres,
          afficherCarte: false,
          chargerItineraire: (_, _) async => null,
        ),
      ),
      GoRoute(path: Routes.accueil, builder: (_, _) => const Text('Accueil')),
      GoRoute(
        path: '/conducteur/:id',
        builder: (_, s) => Text('Profil de ${s.pathParameters['id']}'),
      ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(theme: ThemeData.dark(), routerConfig: router),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('« Toutes » affiche toutes les offres de démo', (tester) async {
    await monterOffres(tester);

    expect(find.text('${offresDemo.length} offres'), findsOneWidget);
    expect(find.byType(OfferCard), findsNWidgets(offresDemo.length));
  });

  testWidgets('« Pour mon trajet » ne garde que les offres compatibles', (
    tester,
  ) async {
    await monterOffres(tester, pourMonTrajet: true);

    expect(find.text('2 offres'), findsOneWidget);
    expect(find.text('Sami Trabelsi'), findsOneWidget);
    expect(find.text('Ines Ben Salah'), findsOneWidget);
    expect(find.text('Youssef Haddad'), findsNothing);
  });

  testWidgets('Le sélecteur passe de « Toutes » à « Pour mon trajet »', (
    tester,
  ) async {
    await monterOffres(tester);

    await tester.tap(find.text('Pour mon trajet'));
    await tester.pumpAndSettle();

    expect(find.byType(OfferCard), findsNWidgets(2));
  });

  testWidgets("Toucher une offre ouvre l'aperçu, pas encore le paiement", (
    tester,
  ) async {
    await monterOffres(tester);

    await tester.tap(find.text('Sami Trabelsi'));
    await tester.pumpAndSettle();

    expect(find.text('Demander une place'), findsOneWidget);
    expect(find.text('Voir le profil'), findsOneWidget);
    expect(find.text('Mode de paiement'), findsNothing);
  });

  testWidgets("L'aperçu est une fenêtre au centre, pas une feuille du bas", (
    tester,
  ) async {
    await monterOffres(tester);

    await tester.tap(find.text('Sami Trabelsi'));
    await tester.pumpAndSettle();

    expect(find.text('Demander une place'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets("Toucher en dehors de l'aperçu le ferme", (tester) async {
    await monterOffres(tester);

    await tester.tap(find.text('Sami Trabelsi'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Demander une place'), findsNothing);
  });

  testWidgets(
    "« Demander une place » dans l'aperçu ouvre « Mode de paiement »",
    (tester) async {
      await monterOffres(tester);

      await tester.tap(find.text('Sami Trabelsi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Demander une place'));
      await tester.pumpAndSettle();

      expect(find.text('Mode de paiement'), findsOneWidget);
      expect(find.text('Voir le profil'), findsNothing);
    },
  );

  testWidgets("« Voir le profil » ouvre le profil du conducteur", (
    tester,
  ) async {
    await monterOffres(tester);

    await tester.tap(find.text('Sami Trabelsi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le profil'));
    await tester.pumpAndSettle();

    expect(find.text('Profil de conducteur-demo-1'), findsOneWidget);
  });

  testWidgets('Aucune offre : message et retour vers l\'Accueil', (
    tester,
  ) async {
    await monterOffres(tester, pourMonTrajet: true, offres: const []);

    expect(find.text('Aucune offre pour votre trajet'), findsOneWidget);
    // Le symbole CarGo, en grand et discret, remplace l'icône de voiture.
    expect(find.byType(SymboleCargo), findsOneWidget);
    expect(find.byIcon(Icons.directions_car_outlined), findsNothing);

    await tester.tap(find.text('Modifier la recherche'));
    await tester.pumpAndSettle();

    expect(find.text('Accueil'), findsOneWidget);
  });

  test('offreCompatible : départ et arrivée à moins de 3 km', () {
    final proche = offresDemo.first; // Ariana Centre → SUP'COM
    final loin = offresDemo.firstWhere(
      (o) => o.conducteurNom == 'Amira Gharbi',
    );

    expect(
      offreCompatible(
        proche,
        depart: rechercheDemo.depart,
        arrivee: rechercheDemo.arrivee,
      ),
      isTrue,
    );
    expect(
      offreCompatible(
        loin,
        depart: rechercheDemo.depart,
        arrivee: rechercheDemo.arrivee,
      ),
      isFalse,
    );
  });

  // La barre du bas (verre) flotte par-dessus la page : la liste passe dessous et
  // garde en bas une marge de la hauteur de la barre (marge basse du Scaffold).
  double margeBasListe(WidgetTester t) =>
      (t.widget<ListView>(find.byType(ListView).first).padding! as EdgeInsets)
          .bottom;

  testWidgets('Sous la barre du bas : la liste garde la place de la barre', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 100);
    addTearDown(tester.view.resetPadding);
    await monterOffres(tester);

    expect(margeBasListe(tester), greaterThanOrEqualTo(100));
  });
}
