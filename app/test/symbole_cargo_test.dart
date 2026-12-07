import 'package:cargo/core/widgets/symbole_cargo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Le symbole a la taille demandée', (tester) async {
    await tester.pumpWidget(const Center(child: SymboleCargo(taille: 120)));

    expect(tester.getSize(find.byType(SymboleCargo)), const Size(120, 120));
  });

  testWidgets('Le symbole est dessiné (route, pointillés et point)', (
    tester,
  ) async {
    await tester.pumpWidget(const Center(child: SymboleCargo(taille: 64)));

    final peinture = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(SymboleCargo),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(peinture.painter, isNotNull);
  });
}
