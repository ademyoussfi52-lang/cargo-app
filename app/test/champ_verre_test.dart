import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';
import 'package:cargo/features/auth/widgets/champ_cargo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

final _formulaire = GlobalKey<FormState>();

Future<void> monterChamp(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    theme: CargoTheme.dark,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formulaire,
          child: ChampCargo(
            label: 'Numéro',
            controller: TextEditingController(),
            validator: (v) => (v ?? '').isEmpty ? 'Champ obligatoire' : null,
          ),
        ),
      ),
    ),
  ),
);

VerreLiquide verreDuChamp(WidgetTester tester) => tester.widget<VerreLiquide>(
  find.ancestor(of: find.text('NUMÉRO'), matching: find.byType(VerreLiquide)),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Le champ est un bloc de verre, étiquette blanche', (
    tester,
  ) async {
    await monterChamp(tester);

    expect(verreDuChamp(tester).couleurBord, isNull);
    expect(
      tester.widget<Text>(find.text('NUMÉRO')).style?.color,
      CargoColors.text,
    );
  });

  testWidgets('Bord vert pendant la saisie', (tester) async {
    await monterChamp(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    expect(verreDuChamp(tester).couleurBord, CargoColors.go);
  });

  testWidgets('Bord rouge en cas d’erreur', (tester) async {
    await monterChamp(tester);
    _formulaire.currentState!.validate();
    await tester.pumpAndSettle();

    expect(verreDuChamp(tester).couleurBord, CargoColors.danger);
    expect(find.text('Champ obligatoire'), findsOneWidget);
  });
}
