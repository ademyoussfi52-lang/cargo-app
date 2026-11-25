import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/features/trajets/carte_page.dart';
import 'package:cargo/models/lieu.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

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

Future<void> ouvrirCarte(
  WidgetTester tester, {
  String cible = Routes.carte,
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
        builder: (_, _) => const CartePage(afficherTuiles: false),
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

void main() {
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

  testWidgets('Toucher la carte pose un repère et Valider renvoie le lieu', (
    tester,
  ) async {
    await ouvrirCarte(tester);

    await tester.tap(find.byKey(const Key('carte')));
    // flutter_map attend la fin du délai « double-tap » avant de valider un tap simple.
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));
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
}
