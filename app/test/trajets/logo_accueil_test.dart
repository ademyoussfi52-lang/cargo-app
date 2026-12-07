import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/auth/widgets/logo_cargo.dart';
import 'package:cargo/features/trajets/logo_accueil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> monterLogo(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    theme: CargoTheme.dark,
    home: const Scaffold(body: Center(child: LogoAccueil(taille: 22))),
  ),
);

void main() {
  testWidgets(
    'Le logo CarGo garde ses couleurs, avec un contour noir dessous',
    (tester) async {
      await monterLogo(tester);

      expect(find.byType(LogoCargo), findsOneWidget);
      final contour = tester.widget<Text>(
        find.byKey(const Key('contour-logo')),
      );
      final trait = contour.style!.foreground!;
      expect(trait.style, PaintingStyle.stroke);
      expect(trait.color, Colors.black);
      expect(trait.strokeWidth, lessThanOrEqualTo(1.5)); // très fin
    },
  );

  testWidgets('Le contour suit exactement les lettres (même taille)', (
    tester,
  ) async {
    await monterLogo(tester);

    final logo = tester.getRect(find.byType(LogoCargo));
    final contour = tester.getRect(find.byKey(const Key('contour-logo')));
    expect(contour.width, closeTo(logo.width, 0.5));
    expect(contour.height, closeTo(logo.height, 0.5));
    expect(contour.center, logo.center);
  });

  testWidgets('TalkBack lit « CarGo » une seule fois', (tester) async {
    final semantique = tester.ensureSemantics();
    await monterLogo(tester);

    expect(find.bySemanticsLabel('CarGo'), findsOneWidget);
    semantique.dispose();
  });
}
