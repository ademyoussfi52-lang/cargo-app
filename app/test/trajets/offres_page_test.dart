import 'dart:async';

import 'package:cargo/features/auth/widgets/logo_cargo.dart';
import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/core/widgets/cargo_widgets.dart';
import 'package:cargo/features/trajets/offres_page.dart';
import 'package:cargo/features/trajets/serveur_trajets.dart';
import 'package:cargo/models/models.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _arianaCentre = Lieu(
  adresse: 'Ariana Centre',
  latitude: 36.8625,
  longitude: 10.1956,
);
const _supcom = Lieu(
  adresse: "SUP'COM, Ariana",
  latitude: 36.8920,
  longitude: 10.1875,
);

Trajet _offre(
  String id,
  String nom, {
  int minutes = 60,
  double note = 4.5,
  DateTime? date,
}) => Trajet(
  id: id,
  conducteurId: 'conducteur-$id',
  conducteurNom: nom,
  conducteurNote: note,
  conducteurNbAvis: 10,
  depart: _arianaCentre,
  arrivee: _supcom,
  dateHeure: date ?? DateTime.now().add(Duration(minutes: minutes)),
  placesLibres: 3,
  prixParPlace: 3,
  statut: StatutTrajet.publie,
);

/// Réponse simulée de `listerOffres` (onglet « Toutes »).
final toutesServeur = [
  _offre('t1', 'Sami Trabelsi'),
  _offre('t2', 'Ines Ben Salah', minutes: 90),
  _offre('t3', 'Youssef Haddad', minutes: 120),
];

/// Réponse simulée de `rechercherTrajets` (onglet « Pour mon trajet »).
final rechercheServeurTest = [_offre('r1', 'Amira Gharbi')];

/// Monte la page Offres derrière un vrai routeur (le sélecteur change l'adresse).
Future<void> monterOffres(
  WidgetTester tester, {
  bool pourMonTrajet = false,
  ChargeurOffres? charger,
  RechercheurOffres? rechercher,
  bool attendre = true,
  DateTime Function()? horloge,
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
          chargerOffres: charger ?? () async => toutesServeur,
          rechercherOffres: rechercher ?? (_, _) async => rechercheServeurTest,
          afficherCarte: false,
          chargerItineraire: (_, _) async => null,
          horloge: horloge ?? DateTime.now,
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
  if (attendre) await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    rechercheCourante.value = null;
    offresModifiees.value = 0;
  });

  testWidgets('« Toutes » affiche les offres renvoyées par le serveur', (
    tester,
  ) async {
    await monterOffres(tester);

    expect(find.text('3 offres'), findsOneWidget);
    expect(find.byType(OfferCard), findsNWidgets(3));
  });

  testWidgets(
    '« Pour mon trajet » envoie au serveur le départ et l\'arrivée choisis',
    (tester) async {
      rechercheCourante.value = RechercheTrajet(
        depart: _arianaCentre,
        arrivee: _supcom,
      );
      Lieu? departEnvoye, arriveeEnvoyee;
      await monterOffres(
        tester,
        pourMonTrajet: true,
        rechercher: (d, a) async {
          departEnvoye = d;
          arriveeEnvoyee = a;
          return rechercheServeurTest;
        },
      );

      expect(departEnvoye, _arianaCentre);
      expect(arriveeEnvoyee, _supcom);
      expect(find.text('1 offre'), findsOneWidget);
      expect(find.text('Amira Gharbi'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('resume-recherche')),
          matching: find.text("Ariana Centre → SUP'COM, Ariana"),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    '« Pour mon trajet » sans trajet choisi : invite à le choisir, sans appel serveur',
    (tester) async {
      var appels = 0;
      await monterOffres(
        tester,
        pourMonTrajet: true,
        rechercher: (_, _) async {
          appels++;
          return const [];
        },
      );

      expect(appels, 0);
      expect(find.text('Choisissez votre trajet'), findsOneWidget);

      await tester.tap(find.text('Choisir mon trajet'));
      await tester.pumpAndSettle();
      expect(find.text('Accueil'), findsOneWidget);
    },
  );

  testWidgets('Le sélecteur passe de « Toutes » à « Pour mon trajet »', (
    tester,
  ) async {
    rechercheCourante.value = RechercheTrajet(
      depart: _arianaCentre,
      arrivee: _supcom,
    );
    await monterOffres(tester);

    await tester.tap(find.text('Pour mon trajet'));
    await tester.pumpAndSettle();

    expect(find.byType(OfferCard), findsOneWidget);
    expect(find.text('Amira Gharbi'), findsOneWidget);
  });

  testWidgets('Pendant le chargement : un indicateur, pas de compteur', (
    tester,
  ) async {
    final reponse = Completer<List<Trajet>>();
    await monterOffres(tester, charger: () => reponse.future, attendre: false);
    await tester.pump();

    expect(find.byKey(const Key('chargement-offres')), findsOneWidget);
    expect(find.byKey(const Key('nb-offres')), findsNothing);

    reponse.complete(toutesServeur);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chargement-offres')), findsNothing);
    expect(find.text('3 offres'), findsOneWidget);
  });

  testWidgets('Serveur injoignable : message, puis « Réessayer » recharge', (
    tester,
  ) async {
    var appels = 0;
    await monterOffres(
      tester,
      charger: () async {
        appels++;
        if (appels == 1) {
          throw FirebaseFunctionsException(
            code: 'unavailable',
            message: 'hors ligne',
          );
        }
        return toutesServeur;
      },
    );

    expect(find.text('Offres indisponibles'), findsOneWidget);
    expect(
      find.text(
        'Le serveur ne répond pas. Vérifiez votre connexion et réessayez.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(appels, 2);
    expect(find.text('3 offres'), findsOneWidget);
  });

  testWidgets('Un trajet publié recharge la liste « Toutes »', (tester) async {
    var appels = 0;
    await monterOffres(
      tester,
      charger: () async {
        appels++;
        return appels == 1
            ? toutesServeur
            : [...toutesServeur, _offre('t4', 'Nouveau Conducteur')];
      },
    );
    expect(find.text('3 offres'), findsOneWidget);

    offresModifiees.value++;
    await tester.pumpAndSettle();

    expect(find.text('4 offres'), findsOneWidget);
  });

  testWidgets('Une nouvelle recherche recharge « Pour mon trajet »', (
    tester,
  ) async {
    rechercheCourante.value = RechercheTrajet(
      depart: _arianaCentre,
      arrivee: _supcom,
    );
    final departs = <Lieu>[];
    await monterOffres(
      tester,
      pourMonTrajet: true,
      rechercher: (d, _) async {
        departs.add(d);
        return rechercheServeurTest;
      },
    );

    // Même trajet cherché une 2e fois : la recherche est quand même relancée.
    rechercheCourante.value = RechercheTrajet(
      depart: _arianaCentre,
      arrivee: _supcom,
    );
    await tester.pumpAndSettle();

    expect(departs, [_arianaCentre, _arianaCentre]);
  });

  testWidgets('Tirer la liste vers le bas la recharge', (tester) async {
    var appels = 0;
    await monterOffres(
      tester,
      charger: () async {
        appels++;
        return toutesServeur;
      },
    );

    await tester.fling(
      find.byType(OfferCard).first,
      const Offset(0, 2000),
      1000,
    );
    await tester.pumpAndSettle();

    expect(appels, 2);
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

    expect(find.text('Profil de conducteur-t1'), findsOneWidget);
  });

  testWidgets('Aucune offre : message et retour vers l\'Accueil', (
    tester,
  ) async {
    rechercheCourante.value = RechercheTrajet(
      depart: _arianaCentre,
      arrivee: _supcom,
    );
    await monterOffres(
      tester,
      pourMonTrajet: true,
      rechercher: (_, _) async => const [],
    );

    expect(find.text('Aucune offre pour votre trajet'), findsOneWidget);
    // Le nom « CarGo » de la page de connexion, à la place de l'icône de voiture.
    expect(find.byType(LogoCargo), findsOneWidget);
    // … en discret (un peu transparent), comme l'était le symbole.
    final voile = tester.widget<Opacity>(
      find.ancestor(of: find.byType(LogoCargo), matching: find.byType(Opacity)),
    );
    expect(voile.opacity, lessThan(0.5));
    expect(find.byIcon(Icons.directions_car_outlined), findsNothing);

    await tester.tap(find.text('Modifier la recherche'));
    await tester.pumpAndSettle();

    expect(find.text('Accueil'), findsOneWidget);
  });

  group('messageErreurTrajets', () {
    String message(String code, [String texte = '']) => messageErreurTrajets(
      FirebaseFunctionsException(code: code, message: texte),
    );

    test('serveur injoignable', () {
      expect(message('unavailable'), contains('Le serveur ne répond pas'));
      expect(
        message('deadline-exceeded'),
        contains('Le serveur ne répond pas'),
      );
    });

    test('identité à vérifier avant de publier', () {
      expect(
        message('failed-precondition', 'VERIFICATION_REQUISE'),
        'Vérifiez votre identité avant de publier un trajet.',
      );
    });

    test('session expirée et données incomplètes', () {
      expect(message('unauthenticated'), 'Session expirée. Reconnectez-vous.');
      expect(
        message('invalid-argument'),
        'Informations du trajet incomplètes.',
      );
    });

    test('toute autre erreur : message générique', () {
      expect(
        messageErreurTrajets(StateError('?')),
        'Une erreur est survenue. Réessayez.',
      );
    });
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

  // Ordre attendu par les passagers : le jour le plus proche d'abord, puis le
  // conducteur le mieux noté ; un trajet déjà parti n'est jamais montré.
  List<String> nomsAffiches(WidgetTester t) =>
      [
        for (final nom in ['Rania', 'Mehdi', 'Salma', 'Karim'])
          if (find.textContaining(nom).evaluate().isNotEmpty) nom,
      ]..sort(
        (a, b) => t
            .getTopLeft(find.textContaining(a).first)
            .dy
            .compareTo(t.getTopLeft(find.textContaining(b).first).dy),
      );

  testWidgets('Offres triées par jour puis par note, trajets passés masqués', (
    tester,
  ) async {
    final maintenant = DateTime(2026, 12, 7, 9);
    await monterOffres(
      tester,
      horloge: () => maintenant,
      charger: () async => [
        _offre('d', 'Karim', note: 5, date: DateTime(2026, 12, 8, 8)),
        _offre('a', 'Rania', note: 3, date: DateTime(2026, 12, 7, 18)),
        _offre('b', 'Mehdi', note: 4.8, date: DateTime(2026, 12, 7, 20)),
        _offre('p', 'Salma', note: 5, date: DateTime(2026, 12, 7, 7)),
      ],
    );

    expect(nomsAffiches(tester), ['Mehdi', 'Rania', 'Karim']);
    expect(find.text('3 offres'), findsOneWidget);
  });

  testWidgets('Un trajet qui part pendant que la page est ouverte disparaît', (
    tester,
  ) async {
    var maintenant = DateTime(2026, 12, 7, 9);
    await monterOffres(
      tester,
      horloge: () => maintenant,
      charger: () async => [
        _offre('a', 'Rania', date: DateTime(2026, 12, 7, 9, 30)),
        _offre('b', 'Mehdi', date: DateTime(2026, 12, 7, 18)),
      ],
    );
    expect(nomsAffiches(tester), ['Rania', 'Mehdi']);

    maintenant = DateTime(2026, 12, 7, 10);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    expect(nomsAffiches(tester), ['Mehdi']);
    expect(find.text('1 offre'), findsOneWidget);
  });
}
