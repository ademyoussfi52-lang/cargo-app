import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/trajets/credit_carte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> monterCredit(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    theme: CargoTheme.dark,
    home: const Scaffold(body: Align(child: CreditCarte())),
  ),
);

void main() {
  testWidgets('Au démarrage, le crédit OpenStreetMap est affiché en entier', (
    tester,
  ) async {
    await monterCredit(tester);

    expect(find.text('© OpenStreetMap'), findsOneWidget);
  });

  testWidgets('Après quelques secondes, il se réduit en une icône ⓘ', (
    tester,
  ) async {
    await monterCredit(tester);
    await tester.pump(dureeCreditVisible);
    await tester.pumpAndSettle();

    expect(find.text('© OpenStreetMap'), findsNothing);
    expect(find.byTooltip('Crédits de la carte'), findsOneWidget);
  });

  testWidgets('L’icône ⓘ est petite et discrète', (tester) async {
    await monterCredit(tester);
    await tester.pump(dureeCreditVisible);
    await tester.pumpAndSettle();

    final taille = tester.getSize(find.byType(CreditCarte));
    expect(taille.width, lessThanOrEqualTo(tailleIconeCredit));
    expect(taille.height, lessThanOrEqualTo(tailleIconeCredit));
  });

  testWidgets('Toucher l’icône réaffiche le crédit', (tester) async {
    await monterCredit(tester);
    await tester.pump(dureeCreditVisible);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Crédits de la carte'));
    await tester.pumpAndSettle();
    expect(find.text('© OpenStreetMap'), findsOneWidget);

    // Il se réduit de nouveau tout seul.
    await tester.pump(dureeCreditVisible);
    await tester.pumpAndSettle();
    expect(find.text('© OpenStreetMap'), findsNothing);
  });
}
