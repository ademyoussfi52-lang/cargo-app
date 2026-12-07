import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/profil/profil_page.dart';
import 'package:cargo/features/profil/profil_public.dart';
import 'package:cargo/features/trajets/barre_onglets.dart';
import 'package:cargo/features/trajets/mode_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

const largeurEcran = 400.0;

/// Monte la barre seule ; renvoie le mode (modifiable) et la liste des onglets touchés.
Future<(ValueNotifier<ModeAccueil>, List<int>)> monterBarre(
  WidgetTester tester, {
  ModeAccueil mode = ModeAccueil.chercher,
  int actif = 0,
}) async {
  tester.view.physicalSize = const Size(largeurEcran, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final notifier = ValueNotifier(mode);
  final touches = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: CargoTheme.dark,
      home: Scaffold(
        bottomNavigationBar: BarreOnglets(
          mode: notifier,
          indexActif: actif,
          onChoisir: touches.add,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (notifier, touches);
}

/// Onglet par son nom (la barre n'affiche que des icônes).
Finder onglet(String label) => find.byKey(Key('onglet-${label.toLowerCase()}'));

double centreX(WidgetTester tester, String label) =>
    tester.getCenter(onglet(label)).dx;

/// Zone des onglets dans la pilule (sans les marges).
const debutOnglets = margeBarre + margeInterieureBarre;
const largeurOnglets = largeurEcran - 2 * debutOnglets;

/// Centre attendu de la colonne [i] (0, 1 ou 2) quand 3 onglets sont affichés.
double colonne(int i) => debutOnglets + largeurOnglets * (2 * i + 1) / 6;

ProfilPublic profilTest() => ProfilPublic.fromJson({
  'id': 'u1',
  'nom': 'Ben Ali',
  'prenom': 'Mouhamed',
  'estVerifie': true,
  'noteMoyenne': 4.8,
  'nbAvis': 12,
  'nbTrajets': 20,
  'membreDepuis': '2025-03-01T10:00:00.000Z',
  'avis': [
    {
      'auteur': 'Hedi T.',
      'note': 5,
      'commentaire': 'Très prudent.',
      'date': null,
    },
  ],
});

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Barre du bas selon le mode', () {
    testWidgets('Mode Chercher : Accueil, Offres et Profil', (tester) async {
      await monterBarre(tester);

      expect(onglet('Accueil'), findsOneWidget);
      expect(onglet('Offres'), findsOneWidget);
      expect(onglet('Profil'), findsOneWidget);
      expect(onglet('Demandes'), findsNothing);
    });

    testWidgets('Mode Publier : Accueil, Demandes et Profil', (tester) async {
      await monterBarre(tester, mode: ModeAccueil.publier);

      expect(onglet('Accueil'), findsOneWidget);
      expect(onglet('Demandes'), findsOneWidget);
      expect(onglet('Profil'), findsOneWidget);
      expect(onglet('Offres'), findsNothing);
    });

    testWidgets('3 onglets répartis sur toute la largeur', (tester) async {
      await monterBarre(tester);

      expect(centreX(tester, 'Accueil'), closeTo(colonne(0), 1));
      expect(centreX(tester, 'Offres'), closeTo(colonne(1), 1));
      expect(centreX(tester, 'Profil'), closeTo(colonne(2), 1));
    });

    testWidgets(
      'Passer à Publier : Offres s’efface en douceur et les onglets se recentrent',
      (tester) async {
        final (mode, _) = await monterBarre(tester);
        final profilAvant = centreX(tester, 'Profil');

        mode.value = ModeAccueil.publier;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        // Au milieu de l'animation : Offres encore là mais en train de partir.
        expect(onglet('Offres'), findsOneWidget);
        expect(onglet('Demandes'), findsOneWidget);
        final offres = tester
            .getSize(find.byKey(const Key('onglet-offres')))
            .width;
        expect(offres, greaterThan(0));
        expect(offres, lessThan(largeurOnglets / 3));

        await tester.pumpAndSettle();
        expect(onglet('Offres'), findsNothing);
        expect(centreX(tester, 'Accueil'), closeTo(colonne(0), 1));
        expect(centreX(tester, 'Demandes'), closeTo(colonne(1), 1));
        expect(centreX(tester, 'Profil'), closeTo(profilAvant, 1));
      },
    );

    testWidgets('Revenir à Chercher : Offres revient, Demandes disparaît', (
      tester,
    ) async {
      final (mode, _) = await monterBarre(tester, mode: ModeAccueil.publier);

      mode.value = ModeAccueil.chercher;
      await tester.pumpAndSettle();

      expect(onglet('Offres'), findsOneWidget);
      expect(onglet('Demandes'), findsNothing);
    });

    testWidgets(
      'Toucher un onglet ouvre la bonne page (numéro de branche du routeur)',
      (tester) async {
        final (mode, touches) = await monterBarre(tester);

        await tester.tap(onglet('Offres'));
        await tester.tap(onglet('Profil'));
        mode.value = ModeAccueil.publier;
        await tester.pumpAndSettle();
        await tester.tap(onglet('Demandes'));
        await tester.tap(onglet('Accueil'));

        expect(touches, [1, 3, 2, 0]);
      },
    );

    testWidgets('Seulement des icônes : pas de texte, nom lu par TalkBack', (
      tester,
    ) async {
      await monterBarre(tester);

      expect(find.text('Accueil'), findsNothing);
      expect(find.text('Offres'), findsNothing);
      expect(find.bySemanticsLabel('Accueil'), findsOneWidget);
      expect(find.bySemanticsLabel('Offres'), findsOneWidget);
      expect(find.bySemanticsLabel('Profil'), findsOneWidget);
    });

    testWidgets('Onglet actif mis en valeur (lu aussi par TalkBack)', (
      tester,
    ) async {
      await monterBarre(tester, actif: 3);

      expect(
        tester.getSemantics(find.byKey(const Key('onglet-profil'))),
        isSemantics(isSelected: true),
      );
      expect(
        tester.getSemantics(find.byKey(const Key('onglet-accueil'))),
        isSemantics(isSelected: false),
      );
    });
  });

  group('Profil indépendant du mode', () {
    for (final mode in ModeAccueil.values) {
      testWidgets('Mode ${mode.name} : toutes les infos sont affichées', (
        tester,
      ) async {
        modeApp.value = mode;
        addTearDown(() => modeApp.value = ModeAccueil.chercher);
        await tester.pumpWidget(
          MaterialApp(
            theme: CargoTheme.dark,
            home: ProfilPage(
              charger: (_) async => profilTest(),
              deconnecter: () async {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mouhamed Ben Ali'), findsOneWidget);
        expect(find.text('Note moyenne'), findsOneWidget);
        expect(find.text('Avis reçus'), findsOneWidget);
        expect(find.text('Très prudent.'), findsOneWidget);
      });
    }
  });

  group('Verre liquide', () {
    testWidgets('La barre est une pilule de verre', (tester) async {
      await monterBarre(tester);

      expect(
        find.ancestor(
          of: onglet('Accueil'),
          matching: find.byWidgetPredicate(
            (w) => w is VerreLiquide && w.teinte == TeinteVerre.sombre,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Seul l’onglet actif est en verre clair', (tester) async {
      await monterBarre(tester, actif: 3);

      final clair = find.byWidgetPredicate(
        (w) => w is VerreLiquide && w.teinte == TeinteVerre.clair,
      );
      expect(clair, findsOneWidget);
      expect(
        find.descendant(of: onglet('Profil'), matching: clair),
        findsOneWidget,
      );
    });

    testWidgets('L’onglet actif est une pilule plus large que haute', (
      tester,
    ) async {
      await monterBarre(tester);

      final pilule = tester.getSize(
        find.descendant(
          of: onglet('Accueil'),
          matching: find.byWidgetPredicate(
            (w) => w is VerreLiquide && w.teinte == TeinteVerre.clair,
          ),
        ),
      );
      expect(pilule.width, closeTo(largeurPiluleActive, 0.5));
      expect(pilule.height, closeTo(hauteurPiluleActive, 0.5));
      expect(pilule.width, greaterThan(pilule.height * 1.5));
    });
  });
}
