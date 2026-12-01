import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/trajets/verre_liquide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> monterVerre(WidgetTester tester, VerreLiquide verre) =>
    tester.pumpWidget(
      MaterialApp(
        theme: CargoTheme.dark,
        home: Scaffold(body: Center(child: verre)),
      ),
    );

void main() {
  testWidgets('Avec flou : ce qui passe derrière (la carte) est flouté', (
    tester,
  ) async {
    await monterVerre(
      tester,
      const VerreLiquide(flou: 22, child: Text('Où allez-vous ?')),
    );

    expect(find.text('Où allez-vous ?'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('Sans flou (fond uni) : pas de BackdropFilter, plus léger', (
    tester,
  ) async {
    await monterVerre(tester, const VerreLiquide(child: Text('Offre')));

    expect(find.text('Offre'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('Le contenu garde sa marge intérieure', (tester) async {
    await monterVerre(
      tester,
      const VerreLiquide(
        padding: EdgeInsets.all(18),
        child: SizedBox(width: 100, height: 40),
      ),
    );

    expect(
      tester.getSize(find.byType(VerreLiquide)),
      const Size(100 + 36, 40 + 36),
    );
  });
}
