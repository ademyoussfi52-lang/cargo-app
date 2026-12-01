import 'package:cargo/core/i18n/choix_langue.dart';
import 'package:cargo/core/i18n/langue.dart';
import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bouton « Langue » placé en haut à droite de l'écran (comme sur Connexion).
Future<void> monterBouton(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: CargoTheme.dark,
      home: const Scaffold(
        body: SafeArea(
          child: Align(alignment: Alignment.topRight, child: BoutonLangue()),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    langueApp.value = Langue.francais;
  });
  tearDown(() => langueApp.value = Langue.francais);

  testWidgets('« Langue » est une fenêtre en verre, pas une feuille du bas', (
    tester,
  ) async {
    await monterBouton(tester);
    await tester.tap(find.byKey(const Key('bouton-langue')));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(
      find.ancestor(
        of: find.text("Choisissez la langue de l'application."),
        matching: find.byWidgetPredicate(
          (w) => w is VerreLiquide && w.flou > 0,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('La fenêtre jaillit du bouton touché (en haut à droite)', (
    tester,
  ) async {
    await monterBouton(tester);
    await tester.tap(find.byKey(const Key('bouton-langue')));
    await tester.pump();

    final zoom = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.text("Choisissez la langue de l'application."),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    final depart = zoom.alignment;
    expect(depart.x, greaterThan(0.5)); // à droite
    expect(depart.y, lessThan(-0.5)); // en haut
  });

  testWidgets('Choisir une langue l’applique et ferme la fenêtre', (
    tester,
  ) async {
    await monterBouton(tester);
    await tester.tap(find.byKey(const Key('bouton-langue')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('langue-en')));
    await tester.pumpAndSettle();

    expect(langueApp.value, Langue.anglais);
    expect(find.text('Choose the app language.'), findsNothing);
  });
}
