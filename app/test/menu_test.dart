import 'dart:io';

import 'package:cargo/core/i18n/choix_langue.dart';
import 'package:cargo/core/i18n/langue.dart';
import 'package:cargo/core/i18n/traductions.dart';
import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/auth/auth_service.dart';
import 'package:cargo/features/demandes/demande_recue.dart';
import 'package:cargo/features/demandes/demandes_page.dart';
import 'package:cargo/features/menu/a_propos_page.dart';
import 'package:cargo/features/menu/aide_page.dart';
import 'package:cargo/features/menu/conditions_page.dart';
import 'package:cargo/features/menu/guide_page.dart';
import 'package:cargo/features/menu/historique.dart';
import 'package:cargo/features/menu/historique_page.dart';
import 'package:cargo/features/menu/menu_lateral.dart';
import 'package:cargo/features/menu/parametres_page.dart';
import 'package:cargo/features/menu/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Une page d'onglet (avec ☰) dans un cadre qui a le menu, comme dans l'app,
/// plus les pages où mènent les rubriques.
Widget _app({
  Widget? onglet,
  String depart = '/onglet',
  Future<void> Function()? deconnecter,
  Future<void> Function(String motDePasse)? supprimerCompte,
}) {
  Widget ecran(String texte) => Scaffold(body: Center(child: Text(texte)));
  final router = GoRouter(
    initialLocation: depart,
    routes: [
      GoRoute(
        path: '/onglet',
        builder: (_, _) => Scaffold(
          drawer: MenuLateral(deconnecter: deconnecter),
          body:
              onglet ??
              const Scaffold(
                body: SafeArea(
                  child: Row(children: [BoutonMenu(), Text('ONGLET')]),
                ),
              ),
        ),
      ),
      GoRoute(
        path: Routes.parametres,
        builder: (_, _) => ParametresPage(supprimerCompte: supprimerCompte),
      ),
      GoRoute(path: Routes.guide, builder: (_, _) => const GuidePage()),
      GoRoute(path: Routes.aide, builder: (_, _) => const AidePage()),
      GoRoute(
        path: Routes.historique,
        builder: (_, _) =>
            HistoriquePage(chargeur: () async => const Historique()),
      ),
      GoRoute(path: Routes.aPropos, builder: (_, _) => const AProposPage()),
      GoRoute(
        path: Routes.conditions,
        builder: (_, _) => const ConditionsPage(),
      ),
      GoRoute(path: Routes.profil, builder: (_, _) => ecran('PROFIL')),
      GoRoute(path: Routes.connexion, builder: (_, _) => ecran('CONNEXION')),
      GoRoute(path: Routes.verification, builder: (_, _) => ecran('VERIF')),
      GoRoute(path: Routes.motDePasseOublie, builder: (_, _) => ecran('OUBLI')),
    ],
  );
  return MaterialApp.router(
    theme: CargoTheme.dark,
    routerConfig: router,
    builder: cadreLangue,
  );
}

Future<void> _ouvrirMenu(WidgetTester t) async {
  await t.tap(find.byKey(const Key('bouton-menu')));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => langueApp.value = Langue.francais);

  Future<void> grandEcran(WidgetTester t) async {
    t.view.physicalSize = const Size(1200, 2600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  group('Menu ☰', () {
    testWidgets('le bouton ☰ ouvre le menu de gauche et ses rubriques', (
      t,
    ) async {
      await grandEcran(t);
      await t.pumpWidget(_app());
      await _ouvrirMenu(t);

      expect(find.byType(Drawer), findsOneWidget);
      for (final texte in [
        'Mon profil',
        'Historique',
        'Paramètres',
        'Comment utiliser CarGo',
        'Aide et questions',
        'À propos de CarGo',
        'Se déconnecter',
      ]) {
        expect(find.text(texte), findsOneWidget, reason: texte);
      }
      // Le menu s'ouvre du côté gauche.
      expect(t.getTopLeft(find.byType(Drawer)).dx, 0);
    });

    testWidgets('sans menu autour, le bouton ☰ ne s\'affiche pas', (t) async {
      await t.pumpWidget(const MaterialApp(home: Scaffold(body: BoutonMenu())));
      expect(find.byKey(const Key('bouton-menu')), findsNothing);
    });

    testWidgets('chaque rubrique ouvre sa page, puis Retour revient', (
      t,
    ) async {
      await grandEcran(t);
      await t.pumpWidget(_app());
      for (final (rubrique, titre) in [
        ('menu-historique', 'Historique'),
        ('menu-parametres', 'Paramètres'),
        ('menu-guide', 'Comment utiliser CarGo'),
        ('menu-aide', 'Aide et questions'),
        ('menu-a-propos', 'À propos de CarGo'),
      ]) {
        await _ouvrirMenu(t);
        await t.tap(find.byKey(Key(rubrique)));
        await t.pumpAndSettle();
        expect(find.byType(Drawer), findsNothing, reason: rubrique);
        expect(find.text(titre), findsOneWidget, reason: rubrique);

        await t.tap(find.byKey(const Key('retour')));
        await t.pumpAndSettle();
        expect(find.text('ONGLET'), findsOneWidget, reason: rubrique);
      }
    });

    testWidgets('« Mon profil » ouvre le profil', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app());
      await _ouvrirMenu(t);
      await t.tap(find.byKey(const Key('menu-profil')));
      await t.pumpAndSettle();
      expect(find.text('PROFIL'), findsOneWidget);
    });

    testWidgets('« Se déconnecter » déconnecte et revient à la connexion', (
      t,
    ) async {
      await grandEcran(t);
      var deconnexions = 0;
      await t.pumpWidget(_app(deconnecter: () async => deconnexions++));
      await _ouvrirMenu(t);
      await t.tap(find.byKey(const Key('menu-deconnexion')));
      await t.pumpAndSettle();
      expect(deconnexions, 1);
      expect(find.text('CONNEXION'), findsOneWidget);
    });

    testWidgets('l\'écran Demandes a aussi le bouton ☰', (t) async {
      await grandEcran(t);
      await t.pumpWidget(
        _app(onglet: const DemandesPage(charger: _aucuneDemande)),
      );
      await _ouvrirMenu(t);
      expect(find.text('Paramètres'), findsOneWidget);
    });
  });

  group('Paramètres', () {
    testWidgets('la langue se choisit dans les Paramètres', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.parametres));
      await t.pumpAndSettle();
      expect(find.text('Français'), findsOneWidget);

      await t.tap(find.byKey(const Key('reglage-langue')));
      await t.pumpAndSettle();
      await t.tap(find.text('العربية'));
      await t.pumpAndSettle();

      expect(langueApp.value, Langue.arabe);
      // « Paramètres » (textContaining : l'arabe est entouré de marques de sens).
      expect(find.textContaining('الإعدادات'), findsOneWidget);
    });

    testWidgets('les notifications se coupent et le choix est retenu', (
      t,
    ) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.parametres));
      await t.pumpAndSettle();
      final interrupteur = find.byKey(const Key('reglage-notifications'));
      expect(t.widget<Switch>(interrupteur).value, isTrue);

      await t.tap(interrupteur);
      await t.pumpAndSettle();

      expect(t.widget<Switch>(interrupteur).value, isFalse);
      expect(await lireNotifications(), isFalse);
    });

    testWidgets('les réglages du compte mènent aux bons écrans', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.parametres));
      await t.pumpAndSettle();
      await t.tap(find.text('Vérifier mon identité'));
      await t.pumpAndSettle();
      expect(find.text('VERIF'), findsOneWidget);

      await t.pumpWidget(_app(depart: Routes.parametres));
      await t.pumpAndSettle();
      await t.tap(find.text('Changer le mot de passe'));
      await t.pumpAndSettle();
      expect(find.text('OUBLI'), findsOneWidget);
    });

    group('« Supprimer le compte »', () {
      Future<void> ouvrir(
        WidgetTester t,
        Future<void> Function(String) f,
      ) async {
        await grandEcran(t);
        await t.pumpWidget(_app(depart: Routes.parametres, supprimerCompte: f));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('reglage-supprimer-compte')));
        await t.pumpAndSettle();
      }

      testWidgets('demande confirmation ; « Annuler » ne supprime rien', (
        t,
      ) async {
        final appels = <String>[];
        await ouvrir(t, (m) async => appels.add(m));
        expect(find.text('Supprimer le compte ?'), findsOneWidget);
        expect(find.byKey(const Key('champ-mdp-suppression')), findsOneWidget);
        await t.tap(find.text('Annuler'));
        await t.pumpAndSettle();
        expect(find.text('Supprimer le compte ?'), findsNothing);
        expect(appels, isEmpty);
      });

      testWidgets('sans mot de passe, rien n\'est envoyé', (t) async {
        final appels = <String>[];
        await ouvrir(t, (m) async => appels.add(m));
        await t.tap(find.byKey(const Key('bouton-confirmer-suppression')));
        await t.pumpAndSettle();
        expect(find.text('Entrez votre mot de passe.'), findsOneWidget);
        expect(appels, isEmpty);
      });

      testWidgets('avec le mot de passe : supprime et revient à la connexion', (
        t,
      ) async {
        final appels = <String>[];
        await ouvrir(t, (m) async => appels.add(m));
        await t.enterText(
          find.byKey(const Key('champ-mdp-suppression')),
          'cargo2026',
        );
        await t.tap(find.byKey(const Key('bouton-confirmer-suppression')));
        await t.pumpAndSettle();
        expect(appels, ['cargo2026']);
        expect(find.text('CONNEXION'), findsOneWidget);
        expect(find.text('Votre compte a été supprimé.'), findsOneWidget);
      });

      testWidgets('mauvais mot de passe : le message reste dans la fenêtre', (
        t,
      ) async {
        await ouvrir(
          t,
          (_) async => throw AuthException('Mot de passe incorrect.'),
        );
        await t.enterText(
          find.byKey(const Key('champ-mdp-suppression')),
          'mauvais',
        );
        await t.tap(find.byKey(const Key('bouton-confirmer-suppression')));
        await t.pumpAndSettle();
        expect(find.text('Mot de passe incorrect.'), findsOneWidget);
        expect(find.text('Supprimer le compte ?'), findsOneWidget);
        expect(find.text('CONNEXION'), findsNothing);
      });
    });

    test('la version affichée est celle du pubspec', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final version = RegExp(
        r'^version:\s*([\d.]+)',
        multiLine: true,
      ).firstMatch(pubspec)!.group(1);
      expect(versionCargo, version);
    });
  });

  group('Comment utiliser CarGo', () {
    testWidgets('montre les étapes du passager puis du conducteur', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.guide));
      await t.pumpAndSettle();
      expect(find.text('Choisissez votre trajet'), findsOneWidget);
      expect(find.text('Notez votre conducteur'), findsOneWidget);

      await t.tap(find.text('Conducteur'));
      await t.pumpAndSettle();
      expect(find.text('Publiez votre trajet'), findsOneWidget);
      expect(find.text('Choisissez votre trajet'), findsNothing);
    });

    testWidgets('« Une question ? » mène à l\'aide', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.guide));
      await t.pumpAndSettle();
      await t.tap(find.text('Une question ?'));
      await t.pumpAndSettle();
      expect(find.text('Aide et questions'), findsOneWidget);
    });
  });

  group('Aide et À propos', () {
    testWidgets('toucher une question affiche sa réponse', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.aide));
      await t.pumpAndSettle();
      const reponse =
          'En envoyant votre demande, choisissez « Espèces » ou « Carte ».';
      expect(find.text(reponse), findsNothing);

      await t.tap(find.text('Comment payer mon trajet ?'));
      await t.pumpAndSettle();
      expect(find.text(reponse), findsOneWidget);
    });

    testWidgets('À propos présente le projet et la version', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.aPropos));
      await t.pumpAndSettle();
      expect(find.textContaining('SUP\'COM'), findsWidgets);
      // L'équipe : chaque personne sur sa ligne, son nom seul (sans rôle).
      for (final nom in [
        'Adem Youssfi',
        'Mohamed Ali Beaoui',
        'Mohamed Hedi Trigui',
        'Youssef Jmail',
      ]) {
        expect(find.text(nom), findsOneWidget, reason: nom);
      }
      expect(find.text('Connexion et profil'), findsNothing);
      expect(find.text('Demandes, avis et notifications'), findsNothing);
      expect(
        find.text('Version {v}'.replaceAll('{v}', versionCargo)),
        findsOneWidget,
      );
    });
  });

  group("Conditions d'utilisation", () {
    const titres = [
      'Le service',
      'Votre compte',
      "Vérification d'identité",
      'Règles pour les conducteurs',
      'Règles pour les passagers',
      'Paiement',
      'Avis et respect',
      'Vos données personnelles',
      'Responsabilité',
      'Modifications',
    ];

    testWidgets('les Paramètres mènent aux conditions', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.parametres));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('reglage-conditions')));
      await t.pumpAndSettle();
      expect(find.text("Conditions d'utilisation"), findsOneWidget);
    });

    testWidgets('À propos mène aussi aux conditions', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.aPropos));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('lien-conditions')));
      await t.pumpAndSettle();
      expect(find.text("Conditions d'utilisation"), findsOneWidget);
    });

    testWidgets('les 10 articles sont numérotés, dans l\'ordre', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(depart: Routes.conditions));
      await t.pumpAndSettle();
      expect(find.textContaining('Dernière mise à jour'), findsOneWidget);
      for (final (i, titre) in titres.indexed) {
        final article = find.byKey(ValueKey('article-${i + 1}'));
        await t.scrollUntilVisible(article, 300);
        expect(
          find.descendant(of: article, matching: find.text(titre)),
          findsOneWidget,
          reason: titre,
        );
        expect(
          find.descendant(of: article, matching: find.text('${i + 1}')),
          findsOneWidget,
          reason: titre,
        );
      }
      await t.scrollUntilVisible(
        find.text('En utilisant CarGo, vous acceptez ces conditions.'),
        300,
      );
    });
  });

  group('Traduction de tout le menu', () {
    /// Textes affichés tels quels dans toutes les langues.
    const universels = {
      'CarGo', 'Car', 'Go', 'Français', 'English', 'العربية', //
      'Adem Youssfi', 'Mohamed Ali Beaoui', 'Mohamed Hedi Trigui',
      'Youssef Jmail',
      'ONGLET', // faux onglet du test
    };
    final francais = RegExp('[éèêëàâçùûîïôœ«»]');
    final arabe = RegExp('[؀-ۿ]');

    /// Tous les textes visibles (Text et Text.rich).
    List<String> textesAffiches(WidgetTester t) => [
      for (final w in t.widgetList<Text>(find.byType(Text)))
        (w.data ?? w.textSpan!.toPlainText()).trim(),
    ].where((s) => s.isNotEmpty).toList();

    /// Le texte français du dictionnaire est affiché alors qu'il a une traduction.
    bool resteEnFrancais(String s, Langue langue) {
      final t = traductions[s];
      if (t == null) return false;
      return (langue == Langue.anglais ? t.$1 : t.$2) != s;
    }

    /// Les textes restés en français dans la langue choisie.
    List<String> nonTraduits(WidgetTester t, Langue langue, String ecran) => [
      for (final s in textesAffiches(t))
        if (!universels.contains(s) &&
            !RegExp(r'^[\d\s.·:/-]+$').hasMatch(s) &&
            (resteEnFrancais(s, langue) ||
                (langue == Langue.anglais
                    ? francais.hasMatch(s)
                    : !arabe.hasMatch(s))))
          '$ecran : « $s »',
    ];

    for (final langue in [Langue.anglais, Langue.arabe]) {
      testWidgets('en ${langue.nom}, aucun texte ne reste en français', (
        t,
      ) async {
        await grandEcran(t);
        langueApp.value = langue;
        final restes = <String>[];

        await t.pumpWidget(_app());
        await _ouvrirMenu(t);
        restes.addAll(nonTraduits(t, langue, 'menu ☰'));

        for (final route in [
          Routes.historique,
          Routes.parametres,
          Routes.guide,
          Routes.aide,
          Routes.aPropos,
          Routes.conditions,
        ]) {
          await t.pumpWidget(_app(depart: route));
          await t.pumpAndSettle();
          if (route == Routes.guide) {
            restes.addAll(nonTraduits(t, langue, route));
            await t.tap(find.text(tr('Conducteur')));
            await t.pumpAndSettle();
          }
          if (route == Routes.aide) {
            // Ouvre chaque question pour vérifier aussi les réponses.
            final questions = find.byType(ExpansionTile);
            for (var i = 0; i < questions.evaluate().length; i++) {
              await t.ensureVisible(questions.at(i));
              await t.tap(questions.at(i));
              await t.pumpAndSettle();
            }
          }
          // Fait défiler les longues pages pour tout construire.
          final liste = find.byType(Scrollable).first;
          for (var i = 0; i < 12; i++) {
            restes.addAll(nonTraduits(t, langue, route));
            await t.drag(liste, const Offset(0, -500));
            await t.pumpAndSettle();
          }
          restes.addAll(nonTraduits(t, langue, route));
        }
        expect(restes.toSet().toList(), isEmpty);
      });
    }
  });
}

/// Faux serveur : aucune demande reçue.
Future<List<DemandeRecue>> _aucuneDemande() async => const [];
