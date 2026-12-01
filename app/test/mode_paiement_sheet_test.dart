import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/demandes/donnees_fictives.dart';
import 'package:cargo/features/demandes/mode_paiement_sheet.dart';
import 'package:cargo/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> ouvrir(
    WidgetTester tester,
    void Function(ModePaiement?) resultat,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CargoTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  resultat(await showModePaiementSheet(context, trajetFictif)),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('Affiche le trajet et les deux modes de paiement', (
    tester,
  ) async {
    await ouvrir(tester, (_) {});
    expect(find.text('Mode de paiement'), findsOneWidget);
    expect(
      find.text("Youssef · 08:00 · Ariana → Campus SUP'COM"),
      findsOneWidget,
    );
    expect(find.text('Espèces'), findsOneWidget);
    expect(find.text('Carte bancaire'), findsOneWidget);
  });

  testWidgets('Espèces est choisi par défaut', (tester) async {
    ModePaiement? choisi;
    await ouvrir(tester, (m) => choisi = m);
    await tester.tap(find.text('Envoyer la demande'));
    await tester.pumpAndSettle();
    expect(choisi, ModePaiement.especes);
    expect(find.textContaining('Demande envoyée à Youssef'), findsOneWidget);
  });

  testWidgets('Choisir « Carte bancaire » renvoie CARTE', (tester) async {
    ModePaiement? choisi;
    await ouvrir(tester, (m) => choisi = m);
    await tester.tap(find.text('Carte bancaire'));
    await tester.pump();
    await tester.tap(find.text('Envoyer la demande'));
    await tester.pumpAndSettle();
    expect(choisi, ModePaiement.carte);
    expect(choisi!.toJson(), 'CARTE');
  });

  testWidgets('Fermer la feuille ne crée pas de demande', (tester) async {
    ModePaiement? choisi = ModePaiement.especes;
    await ouvrir(tester, (m) => choisi = m);
    await tester.tapAt(const Offset(10, 10)); // toucher en dehors de la feuille
    await tester.pumpAndSettle();
    expect(choisi, isNull);
    expect(find.textContaining('Demande envoyée'), findsNothing);
  });

  testWidgets('Fenêtre « Mode de paiement » en verre, avec sa poignée', (
    tester,
  ) async {
    await ouvrir(tester, (_) {});

    expect(
      find.ancestor(
        of: find.text('Espèces'),
        matching: find.byWidgetPredicate(
          (w) => w is VerreLiquide && w.flou > 0,
        ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('poignee-feuille')), findsOneWidget);
  });
}
