import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/avis/notation_page.dart';
import 'package:cargo/features/demandes/donnees_fictives.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> afficher(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CargoTheme.dark,
        home: NotationPage(trajetId: trajetFictif.id, trajet: trajetFictif),
      ),
    );
  }

  FilledButton bouton(WidgetTester tester) => tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Envoyer mon avis'),
  );

  testWidgets('Affiche le conducteur et le trajet', (tester) async {
    await afficher(tester);
    expect(find.text('TRAJET TERMINÉ'), findsOneWidget);
    expect(find.text('Youssef'), findsOneWidget);
    expect(find.text('YO'), findsOneWidget);
    expect(find.text("Ariana → Campus SUP'COM · 08:00"), findsOneWidget);
    expect(find.text('Notez votre trajet'), findsOneWidget);
  });

  testWidgets('Envoi impossible tant qu’aucune étoile n’est choisie', (
    tester,
  ) async {
    await afficher(tester);
    expect(find.text('Touchez une étoile pour noter'), findsOneWidget);
    expect(bouton(tester).onPressed, isNull);
  });

  testWidgets('Toucher la 4e étoile : « Très bien · 4 sur 5 »', (tester) async {
    await afficher(tester);
    await tester.tap(find.byKey(const ValueKey('etoile-4')));
    await tester.pump();
    expect(find.text('Très bien · 4 sur 5'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
    expect(bouton(tester).onPressed, isNotNull);
  });

  testWidgets('Envoyer affiche le remerciement', (tester) async {
    await afficher(tester);
    await tester.tap(find.byKey(const ValueKey('etoile-5')));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Conducteur ponctuel');
    await tester.tap(find.text('Envoyer mon avis'));
    await tester.pump();
    expect(find.text('Merci !'), findsOneWidget);
    expect(find.textContaining('5 sur 5'), findsOneWidget);
    expect(find.text('Envoyer mon avis'), findsNothing);
  });

  testWidgets('Badge et bloc des étoiles en verre', (tester) async {
    await afficher(tester);

    for (final texte in ['TRAJET TERMINÉ', 'Touchez une étoile pour noter']) {
      expect(
        find.ancestor(
          of: find.text(texte),
          matching: find.byType(VerreLiquide),
        ),
        findsOneWidget,
      );
    }
  });
}
