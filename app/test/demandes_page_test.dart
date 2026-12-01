import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/demandes/demande_recue.dart';
import 'package:cargo/features/demandes/demandes_page.dart';
import 'package:cargo/features/demandes/donnees_fictives.dart';
import 'package:cargo/features/demandes/format.dart';
import 'package:cargo/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  DemandeRecue demande(String id, String nom, StatutDemande statut) =>
      DemandeRecue(
        demande: Demande(
          id: id,
          trajetId: trajetFictif.id,
          passagerId: 'p-$id',
          passagerNom: nom,
          date: DateTime.now(),
          statut: statut,
          modePaiement: ModePaiement.especes,
        ),
        trajet: trajetFictif,
      );

  Future<void> afficher(WidgetTester tester, List<DemandeRecue> liste) async {
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CargoTheme.dark,
        home: DemandesPage(demandes: liste),
      ),
    );
  }

  testWidgets('Affiche passager, trajet, heure et paiement', (tester) async {
    await afficher(tester, [
      demande('d1', 'Hedi TRIGUI', StatutDemande.enAttente),
    ]);
    expect(find.text('Hedi TRIGUI'), findsOneWidget);
    expect(find.text('HT'), findsOneWidget);
    expect(find.text("Ariana → Campus SUP'COM"), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('Espèces'), findsOneWidget);
    expect(find.text("NOUVELLE DEMANDE · À L'INSTANT"), findsOneWidget);
    expect(find.text('Accepter'), findsOneWidget);
    expect(find.text('Refuser'), findsOneWidget);
  });

  testWidgets('Accepter passe la demande à « Acceptée »', (tester) async {
    await afficher(tester, [
      demande('d1', 'Hedi TRIGUI', StatutDemande.enAttente),
    ]);
    await tester.tap(find.text('Accepter'));
    await tester.pump();
    expect(find.textContaining('ACCEPTÉE'), findsOneWidget);
    expect(find.text('Accepter'), findsNothing);
    expect(
      find.textContaining('Place réservée pour Hedi TRIGUI'),
      findsOneWidget,
    );
  });

  testWidgets('Refuser passe la demande à « Refusée »', (tester) async {
    await afficher(tester, [
      demande('d1', 'Hedi TRIGUI', StatutDemande.enAttente),
      demande('d2', 'Youssef Jmail', StatutDemande.enAttente),
    ]);
    await tester.tap(find.text('Refuser').first);
    await tester.pump();
    expect(find.textContaining('REFUSÉE'), findsOneWidget);
    // l'autre demande reste à traiter
    expect(find.text('Accepter'), findsOneWidget);
  });

  testWidgets('Une demande déjà traitée n’a pas de boutons', (tester) async {
    await afficher(tester, [
      demande('d1', 'Mouhamed Ali', StatutDemande.acceptee),
    ]);
    expect(find.text('Accepter'), findsNothing);
    expect(find.text('Refuser'), findsNothing);
  });

  testWidgets('Liste vide : message « Aucune demande »', (tester) async {
    await afficher(tester, []);
    expect(find.text('Aucune demande pour le moment'), findsOneWidget);
  });

  test('initiales() : comme les maquettes', () {
    expect(initiales('Hedi TRIGUI'), 'HT');
    expect(initiales('Youssef'), 'YO');
    expect(initiales('  '), '?');
  });

  test('depuis() : temps relatif', () {
    final t0 = DateTime(2026, 12, 1, 10, 0);
    expect(depuis(t0, maintenant: t0), "à l'instant");
    expect(
      depuis(t0, maintenant: t0.add(const Duration(minutes: 5))),
      'il y a 5 min',
    );
    expect(
      depuis(t0, maintenant: t0.add(const Duration(hours: 2))),
      'il y a 2 h',
    );
    expect(depuis(t0, maintenant: t0.add(const Duration(days: 2))), '01/12');
  });

  // La barre du bas (verre) flotte par-dessus la page : la liste passe dessous et
  // garde en bas une marge de la hauteur de la barre (marge basse du Scaffold).
  double margeBasListe(WidgetTester t) =>
      (t.widget<ListView>(find.byType(ListView).first).padding! as EdgeInsets)
          .bottom;

  testWidgets(
    'Sous la barre du bas : les demandes gardent la place de la barre',
    (tester) async {
      tester.view.padding = FakeViewPadding(
        bottom: 100 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetPadding);
      await afficher(tester, const []);
      await tester.pumpAndSettle();

      expect(margeBasListe(tester), greaterThanOrEqualTo(100));
    },
  );

  testWidgets('Carte de demande en verre, bord vert si en attente', (
    tester,
  ) async {
    await afficher(tester, [
      demande('1', 'Hedi Trigui', StatutDemande.enAttente),
      demande('2', 'Youssef Jmail', StatutDemande.acceptee),
    ]);
    await tester.pumpAndSettle();

    VerreLiquide carteDe(String nom) => tester.widget<VerreLiquide>(
      find
          .ancestor(of: find.text(nom), matching: find.byType(VerreLiquide))
          .first,
    );
    expect(carteDe('Hedi Trigui').couleurBord, CargoColors.go);
    expect(carteDe('Youssef Jmail').couleurBord, isNull);
  });
}
