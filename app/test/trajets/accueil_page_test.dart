import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/features/trajets/accueil_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Monte l'écran Accueil (sans tuiles de carte) avec une fausse page Offres.
/// [verifie] : réponse simulée de la garde « identité vérifiée » avant de publier.
Future<void> monterAccueil(WidgetTester tester, {bool verifie = true}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final router = GoRouter(initialLocation: Routes.accueil, routes: [
    GoRoute(
      path: Routes.accueil,
      builder: (_, _) => AccueilPage(afficherCarte: false, verifierIdentite: (_) async => verifie),
    ),
    GoRoute(path: Routes.offres, builder: (_, s) => Text('Offres ${s.uri.queryParameters['filtre']}')),
  ]);
  await tester.pumpWidget(MaterialApp.router(theme: ThemeData.dark(), routerConfig: router));
  await tester.pumpAndSettle();
}

Future<void> choisir(WidgetTester tester, String champ, String adresse) async {
  await tester.tap(find.byKey(Key(champ)));
  await tester.pumpAndSettle();
  // La liste de la feuille est paresseuse : défiler jusqu'au lieu.
  await tester.scrollUntilVisible(find.text(adresse), 100, scrollable: find.byType(Scrollable).last);
  await tester.tap(find.text(adresse));
  await tester.pumpAndSettle();
}

Future<void> toucher(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mode « Chercher » par défaut, sans prix ni places', (tester) async {
    await monterAccueil(tester);

    expect(find.text('Où allez-vous ?'), findsOneWidget);
    expect(find.text('Chercher un trajet'), findsOneWidget);
    expect(find.byKey(const Key('champ-prix')), findsNothing);
  });

  testWidgets('Chercher sans lieux affiche une erreur', (tester) async {
    await monterAccueil(tester);

    await toucher(tester, find.text('Chercher un trajet'));

    expect(find.text('Choisissez un départ et une arrivée.'), findsOneWidget);
  });

  testWidgets('Choisir départ et arrivée puis chercher ouvre « Pour mon trajet »', (tester) async {
    await monterAccueil(tester);

    await choisir(tester, 'champ-depart', 'Ariana Centre');
    await choisir(tester, 'champ-arrivee', "SUP'COM, Ariana");
    expect(find.text('Ariana Centre'), findsOneWidget);

    await toucher(tester, find.text('Chercher un trajet'));

    expect(find.text('Offres monTrajet'), findsOneWidget);
  });

  testWidgets('Inverser échange départ et arrivée', (tester) async {
    await monterAccueil(tester);
    await choisir(tester, 'champ-depart', 'La Marsa');

    await toucher(tester, find.byTooltip('Inverser'));

    final arrivee = find.descendant(of: find.byKey(const Key('champ-arrivee')), matching: find.text('La Marsa'));
    expect(arrivee, findsOneWidget);
  });

  testWidgets('Mode « Publier » : places réglables et publication simulée', (tester) async {
    await monterAccueil(tester);

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    expect(find.text('Proposez un trajet'), findsOneWidget);
    expect(find.text('3 places'), findsOneWidget);

    await toucher(tester, find.byTooltip('Plus de places'));
    expect(find.text('4 places'), findsOneWidget);

    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    await toucher(tester, find.text('Publier le trajet'));

    expect(find.textContaining('Trajet publié'), findsOneWidget);
  });

  testWidgets('Publier sans identité vérifiée ne publie pas', (tester) async {
    await monterAccueil(tester, verifie: false);

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    await toucher(tester, find.byTooltip('Plus de places'));
    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    await toucher(tester, find.text('Publier le trajet'));

    expect(find.textContaining('Trajet publié'), findsNothing);
  });
}
