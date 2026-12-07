import 'dart:async';

import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/features/trajets/adresse.dart';
import 'package:cargo/features/trajets/carte_page.dart';
import 'package:cargo/features/trajets/position.dart';
import 'package:cargo/models/lieu.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

/// Page d'accueil factice qui ouvre la Carte et affiche le lieu renvoyé.
class _Appelant extends StatefulWidget {
  const _Appelant({required this.cible});
  final String cible;

  @override
  State<_Appelant> createState() => _AppelantState();
}

class _AppelantState extends State<_Appelant> {
  String _resultat = 'aucun';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text('Résultat : $_resultat'),
          ElevatedButton(
            onPressed: () async {
              final lieu = await context.push<Lieu>(widget.cible);
              setState(() => _resultat = lieu?.adresse ?? 'annulé');
            },
            child: const Text('Ouvrir la carte'),
          ),
        ],
      ),
    );
  }
}

/// [adresse] : faux géocodage inverse (par défaut : aucun nom trouvé).
/// [localiser] : faux GPS (par défaut : position refusée).
Future<void> ouvrirCarte(
  WidgetTester tester, {
  String cible = Routes.carte,
  ChercheurAdresse? adresse,
  Localisateur? localiser,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => _Appelant(cible: cible),
      ),
      GoRoute(
        path: Routes.carte,
        builder: (_, _) => CartePage(
          afficherTuiles: false,
          chercherAdresse: adresse ?? (_) async => null,
          localiser:
              localiser ??
              () async =>
                  throw const PositionIndisponible(ProblemePosition.refusee),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(theme: ThemeData.dark(), routerConfig: router),
  );
  await tester.tap(find.text('Ouvrir la carte'));
  await tester.pumpAndSettle();
}

/// Bouton « Valider ce point » (FilledButton à l'intérieur de CargoButton).
FilledButton boutonValider(WidgetTester tester) => tester.widget<FilledButton>(
  find.ancestor(
    of: find.text('Valider ce point'),
    matching: find.byType(FilledButton),
  ),
);

/// Touche le centre de la carte (flutter_map attend la fin du délai « double-tap »).
Future<void> toucherCarte(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('carte')));
  await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));
}

void main() {
  group('Ma position (GPS)', () {
    const ici = LatLng(36.8920, 10.1875);

    testWidgets("À l'ouverture : point bleu là où se trouve l'utilisateur", (
      tester,
    ) async {
      await ouvrirCarte(tester, localiser: () async => ici);

      final marqueur = tester
          .widget<MarkerLayer>(find.byType(MarkerLayer))
          .markers
          .singleWhere((m) => m.key == const Key('ma-position'));
      expect(marqueur.point, ici);
      // Aucun repère posé : il faut toujours choisir un point.
      expect(boutonValider(tester).onPressed, isNull);
    });

    testWidgets('Position refusée : pas de point bleu, carte utilisable', (
      tester,
    ) async {
      await ouvrirCarte(tester);

      expect(find.byKey(const Key('ma-position')), findsNothing);
      expect(find.byKey(const Key('carte')), findsOneWidget);
    });

    testWidgets("« Ma position » pose le repère et le renvoie à l'appelant", (
      tester,
    ) async {
      await ouvrirCarte(
        tester,
        localiser: () async => ici,
        adresse: (_) async => "SUP'COM, Ariana",
      );

      await tester.tap(find.byKey(const Key('bouton-ma-position')));
      await tester.pumpAndSettle();
      expect(find.text("SUP'COM, Ariana"), findsOneWidget);

      await tester.tap(find.text('Valider ce point'));
      await tester.pumpAndSettle();
      expect(find.text("Résultat : SUP'COM, Ariana"), findsOneWidget);
    });

    testWidgets('« Ma position » refusée : message, aucun repère', (
      tester,
    ) async {
      await ouvrirCarte(tester);

      await tester.tap(find.byKey(const Key('bouton-ma-position')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "CarGo n'a pas accès à votre position. Autorisez-la pour l'utiliser comme départ.",
        ),
        findsOneWidget,
      );
      expect(boutonValider(tester).onPressed, isNull);
    });
  });

  testWidgets(
    'Le nom réel du lieu s\'affiche et est renvoyé à l\'écran appelant',
    (tester) async {
      LatLng? demande;
      await ouvrirCarte(
        tester,
        adresse: (p) async {
          demande = p;
          return 'Avenue Habib Bourguiba, La Marsa';
        },
      );

      await toucherCarte(tester);
      await tester.pumpAndSettle();

      expect(demande, isNotNull);
      expect(find.text('Avenue Habib Bourguiba, La Marsa'), findsOneWidget);
      expect(find.textContaining('Point sur la carte'), findsNothing);

      await tester.tap(find.text('Valider ce point'));
      await tester.pumpAndSettle();

      expect(
        find.text('Résultat : Avenue Habib Bourguiba, La Marsa'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Pendant la recherche du nom, « Valider » attend', (
    tester,
  ) async {
    final reponse = Completer<String?>();
    await ouvrirCarte(tester, adresse: (_) => reponse.future);

    await toucherCarte(tester);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text("Recherche de l'adresse…"), findsOneWidget);
    expect(boutonValider(tester).onPressed, isNull);

    reponse.complete('El Manar 2, Tunis');
    await tester.pumpAndSettle();

    expect(find.text('El Manar 2, Tunis'), findsOneWidget);
    expect(boutonValider(tester).onPressed, isNotNull);
  });

  testWidgets(
    'Départ par défaut, « Valider » désactivé tant que rien n\'est posé',
    (tester) async {
      await ouvrirCarte(tester);

      expect(find.text('Choisir le départ'), findsOneWidget);
      expect(
        find.text('Touchez la carte pour placer le repère.'),
        findsOneWidget,
      );
      expect(boutonValider(tester).onPressed, isNull);
    },
  );

  testWidgets('Sans nom trouvé (hors ligne) : repli sur les coordonnées', (
    tester,
  ) async {
    await ouvrirCarte(tester);

    await toucherCarte(tester);
    await tester.pumpAndSettle();

    expect(find.byType(MarkerLayer), findsOneWidget);
    expect(find.textContaining('Point sur la carte'), findsOneWidget);

    await tester.tap(find.text('Valider ce point'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Résultat : Point sur la carte'),
      findsOneWidget,
    );
  });

  testWidgets('?pour=arrivee affiche « Choisir l\'arrivée »', (tester) async {
    await ouvrirCarte(tester, cible: '${Routes.carte}?pour=arrivee');

    expect(find.text("Choisir l'arrivée"), findsOneWidget);
  });

  testWidgets('Retour sans choisir ne renvoie rien', (tester) async {
    await ouvrirCarte(tester);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

    expect(find.text('Résultat : annulé'), findsOneWidget);
  });

  testWidgets(
    'Verre liquide : en-tête et panneau du bas en verre flouté sur la carte',
    (tester) async {
      await ouvrirCarte(tester);

      Finder verreFloute(Finder contenu) => find.ancestor(
        of: contenu,
        matching: find.byWidgetPredicate(
          (w) => w is VerreLiquide && w.flou > 0,
        ),
      );
      expect(verreFloute(find.text('Choisir le départ')), findsOneWidget);
      expect(verreFloute(find.text('Valider ce point')), findsOneWidget);
    },
  );
}
