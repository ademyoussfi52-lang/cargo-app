import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/profil/profil_page.dart';
import 'package:cargo/features/profil/profil_public.dart';
import 'package:cargo/features/trajets/barre_onglets.dart';
import 'package:cargo/features/trajets/mode_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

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

double centreX(WidgetTester tester, String label) =>
    tester.getCenter(find.text(label)).dx;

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

      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Offres'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Demandes'), findsNothing);
    });

    testWidgets('Mode Publier : Accueil, Demandes et Profil', (tester) async {
      await monterBarre(tester, mode: ModeAccueil.publier);

      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Demandes'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Offres'), findsNothing);
    });

    testWidgets('3 onglets répartis sur toute la largeur', (tester) async {
      await monterBarre(tester);

      expect(centreX(tester, 'Accueil'), closeTo(largeurEcran / 6, 1));
      expect(centreX(tester, 'Offres'), closeTo(largeurEcran / 2, 1));
      expect(centreX(tester, 'Profil'), closeTo(largeurEcran * 5 / 6, 1));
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
        expect(find.text('Offres'), findsOneWidget);
        expect(find.text('Demandes'), findsOneWidget);
        final offres = tester
            .getSize(find.byKey(const Key('onglet-offres')))
            .width;
        expect(offres, greaterThan(0));
        expect(offres, lessThan(largeurEcran / 3));

        await tester.pumpAndSettle();
        expect(find.text('Offres'), findsNothing);
        expect(centreX(tester, 'Accueil'), closeTo(largeurEcran / 6, 1));
        expect(centreX(tester, 'Demandes'), closeTo(largeurEcran / 2, 1));
        expect(centreX(tester, 'Profil'), closeTo(profilAvant, 1));
      },
    );

    testWidgets('Revenir à Chercher : Offres revient, Demandes disparaît', (
      tester,
    ) async {
      final (mode, _) = await monterBarre(tester, mode: ModeAccueil.publier);

      mode.value = ModeAccueil.chercher;
      await tester.pumpAndSettle();

      expect(find.text('Offres'), findsOneWidget);
      expect(find.text('Demandes'), findsNothing);
    });

    testWidgets(
      'Toucher un onglet ouvre la bonne page (numéro de branche du routeur)',
      (tester) async {
        final (mode, touches) = await monterBarre(tester);

        await tester.tap(find.text('Offres'));
        await tester.tap(find.text('Profil'));
        mode.value = ModeAccueil.publier;
        await tester.pumpAndSettle();
        await tester.tap(find.text('Demandes'));
        await tester.tap(find.text('Accueil'));

        expect(touches, [1, 3, 2, 0]);
      },
    );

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

  group('Profil selon le mode', () {
    Future<void> monterProfil(
      WidgetTester tester, {
      required bool infosConducteur,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CargoTheme.dark,
          home: ProfilPage(
            infosConducteur: infosConducteur,
            charger: (_) async => profilTest(),
            deconnecter: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Mode Chercher (passager) : pas de note moyenne ni d’avis', (
      tester,
    ) async {
      await monterProfil(tester, infosConducteur: false);

      expect(find.text('Mouhamed Ben Ali'), findsOneWidget);
      expect(find.text('Note moyenne'), findsNothing);
      expect(find.text('Avis'), findsNothing);
      expect(find.text('Avis reçus'), findsNothing);
      expect(find.text('Très prudent.'), findsNothing);
      expect(find.textContaining('Membre depuis'), findsOneWidget);
    });

    testWidgets('Mode Publier (conducteur) : note moyenne et avis affichés', (
      tester,
    ) async {
      await monterProfil(tester, infosConducteur: true);

      expect(find.text('Note moyenne'), findsOneWidget);
      expect(find.text('Avis reçus'), findsOneWidget);
      expect(find.text('Très prudent.'), findsOneWidget);
    });
  });
}
