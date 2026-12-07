import 'dart:async';

import 'package:cargo/features/profil/profil_conducteur_page.dart';
import 'package:cargo/features/profil/profil_page.dart';
import 'package:cargo/features/profil/profil_public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

ProfilPublic _profil({bool verifie = true, List<AvisRecu>? avis}) =>
    ProfilPublic.fromJson({
      'id': 'u1',
      'nom': 'Jmail',
      'prenom': 'Youssef',
      'estVerifie': verifie,
      'noteMoyenne': 4.86,
      'nbAvis': 211,
      'nbTrajets': 348,
      'membreDepuis': '2025-03-01T10:00:00.000Z',
      'avis':
          (avis ??
                  [
                    const AvisRecu(
                      auteur: 'Hedi T.',
                      note: 5,
                      commentaire: 'Ponctuel et très prudent.',
                      date: null,
                    ),
                    const AvisRecu(
                      auteur: 'Mouhamed Ali B.',
                      note: 4,
                      commentaire: 'Un peu de retard.',
                      date: null,
                    ),
                  ])
              .map((a) => a.toJson())
              .toList(),
    });

Widget _app(Widget page) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => page),
      GoRoute(
        path: '/connexion',
        builder: (_, _) => const Scaffold(body: Text('CONNEXION')),
      ),
      GoRoute(
        path: '/verification',
        // Simule l'écran de vérification : « VERIFICATION » = documents envoyés → pop(true)
        builder: (ctx, _) => Scaffold(
          body: TextButton(
            onPressed: () => ctx.pop(true),
            child: const Text('VERIFICATION'),
          ),
        ),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
    'après une vérification réussie, le profil se recharge (badge, plus de bouton)',
    (t) async {
      var appels = 0;
      await t.pumpWidget(
        _app(
          ProfilPage(
            charger: (_) async => _profil(verifie: ++appels > 1),
            deconnecter: () async {},
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Vérifier mon identité'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Vérifier mon identité'));
      await t.pumpAndSettle();
      await t.tap(find.text('VERIFICATION')); // documents envoyés
      await t.pumpAndSettle();
      expect(appels, 2);
      expect(find.text('Identité vérifiée'), findsOneWidget);
      expect(find.text('Vérifier mon identité'), findsNothing);
    },
  );

  group('ProfilPublic', () {
    test('lit le JSON du serveur', () {
      final p = _profil();
      expect(p.nomComplet, 'Youssef Jmail');
      expect(p.initiales, 'YJ');
      expect(p.membreDepuis.year, 2025);
      expect(p.avis, hasLength(2));
      expect(p.avis.first.auteur, 'Hedi T.');
    });

    test('note à la française, tiret si aucun avis', () {
      expect(_profil().noteTexte, '4,9');
      final sansAvis = ProfilPublic.fromJson({
        ..._profil().toJson(),
        'nbAvis': 0,
        'noteMoyenne': 0,
      });
      expect(sansAvis.noteTexte, '–');
    });
  });

  group('ProfilConducteurPage', () {
    testWidgets('affiche le profil du conducteur demandé', (t) async {
      String? idDemande;
      await t.pumpWidget(
        _app(
          ProfilConducteurPage(
            conducteurId: 'u1',
            charger: (id) async {
              idDemande = id;
              return _profil();
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(idDemande, 'u1');
      expect(find.text('Youssef Jmail'), findsOneWidget);
      expect(find.text('4,9'), findsOneWidget);
      expect(find.text('211'), findsOneWidget);
      expect(find.text('348'), findsOneWidget);
      expect(find.text('Hedi T.'), findsOneWidget);
      expect(find.text('Ponctuel et très prudent.'), findsOneWidget);
      // Pas d'actions personnelles sur le profil d'un autre
      expect(find.text('Se déconnecter'), findsNothing);
    });

    testWidgets('message clair quand il n\'y a pas encore d\'avis', (t) async {
      await t.pumpWidget(
        _app(
          ProfilConducteurPage(
            conducteurId: 'u1',
            charger: (_) async => _profil(avis: []),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Pas encore d\'avis'), findsOneWidget);
    });
  });

  group('ProfilPage (mon profil)', () {
    testWidgets('chargement puis contenu', (t) async {
      final c = Completer<ProfilPublic>();
      await t.pumpWidget(
        _app(ProfilPage(charger: (_) => c.future, deconnecter: () async {})),
      );
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      c.complete(_profil());
      await t.pumpAndSettle();
      expect(find.text('Youssef Jmail'), findsOneWidget);
    });

    testWidgets('erreur puis « Réessayer » recharge', (t) async {
      var appels = 0;
      await t.pumpWidget(
        _app(
          ProfilPage(
            charger: (_) async {
              appels++;
              if (appels == 1) throw Exception('réseau');
              return _profil();
            },
            deconnecter: () async {},
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Réessayer'), findsOneWidget);
      await t.tap(find.text('Réessayer'));
      await t.pumpAndSettle();
      expect(appels, 2);
      expect(find.text('Youssef Jmail'), findsOneWidget);
    });

    testWidgets('non vérifié → bouton vers la vérification', (t) async {
      await t.pumpWidget(
        _app(
          ProfilPage(
            charger: (_) async => _profil(verifie: false),
            deconnecter: () async {},
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Vérifier mon identité'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Vérifier mon identité'));
      await t.pumpAndSettle();
      expect(find.text('VERIFICATION'), findsOneWidget);
    });

    testWidgets('vérifié → badge, pas de bouton de vérification', (t) async {
      await t.pumpWidget(
        _app(
          ProfilPage(charger: (_) async => _profil(), deconnecter: () async {}),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Identité vérifiée'), findsOneWidget);
      expect(find.text('Vérifier mon identité'), findsNothing);
    });

    testWidgets('« Se déconnecter » déconnecte et revient à la connexion', (
      t,
    ) async {
      var deconnecte = false;
      await t.pumpWidget(
        _app(
          ProfilPage(
            charger: (_) async => _profil(),
            deconnecter: () async => deconnecte = true,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Se déconnecter'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Se déconnecter'));
      await t.pumpAndSettle();
      expect(deconnecte, isTrue);
      expect(find.text('CONNEXION'), findsOneWidget);
    });
  });

  // La barre du bas (verre) flotte par-dessus la page : la liste passe dessous et
  // garde en bas une marge de la hauteur de la barre (marge basse du Scaffold).
  double margeBasListe(WidgetTester t) =>
      (t.widget<ListView>(find.byType(ListView).first).padding! as EdgeInsets)
          .bottom;

  testWidgets('Sous la barre du bas : le profil garde la place de la barre', (
    t,
  ) async {
    t.view.padding = FakeViewPadding(bottom: 100 * t.view.devicePixelRatio);
    addTearDown(t.view.resetPadding);
    await t.pumpWidget(
      _app(
        ProfilPage(charger: (_) async => _profil(), deconnecter: () async {}),
      ),
    );
    await t.pumpAndSettle();

    expect(margeBasListe(t), greaterThanOrEqualTo(100));
  });

  group('Verre liquide', () {
    Finder dansVerre(Finder f) =>
        find.ancestor(of: f, matching: find.byType(VerreLiquide));

    testWidgets('avatar, badge, tuiles et avis en verre', (t) async {
      await t.pumpWidget(
        _app(
          ProfilPage(
            charger: (_) async => _profil(
              avis: const [
                AvisRecu(
                  auteur: 'Hedi T.',
                  note: 5,
                  commentaire: 'Très prudent.',
                  date: null,
                ),
              ],
            ),
            deconnecter: () async {},
          ),
        ),
      );
      await t.pumpAndSettle();

      // Anneau de verre clair autour de l'avatar.
      expect(
        find.ancestor(
          of: find.text('YJ'),
          matching: find.byWidgetPredicate(
            (w) => w is VerreLiquide && w.teinte == TeinteVerre.clair,
          ),
        ),
        findsOneWidget,
      );
      expect(dansVerre(find.text('Identité vérifiée')), findsWidgets);
      expect(dansVerre(find.text('Note moyenne')), findsWidgets);
      expect(dansVerre(find.text('Très prudent.')), findsWidgets);
    });

    testWidgets('la langue n'
        'est plus dans le Profil (elle est dans Paramètres)', (t) async {
      await t.pumpWidget(
        _app(
          ProfilPage(charger: (_) async => _profil(), deconnecter: () async {}),
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Se déconnecter'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Langue'), findsNothing);
      expect(find.byKey(const Key('tuile-langue')), findsNothing);
    });

    testWidgets('carte « Pour publier un trajet » en verre', (t) async {
      await t.pumpWidget(
        _app(
          ProfilPage(
            charger: (_) async => _profil(verifie: false),
            deconnecter: () async {},
          ),
        ),
      );
      await t.pumpAndSettle();

      await t.scrollUntilVisible(find.text('Pour publier un trajet'), 300);
      expect(dansVerre(find.text('Pour publier un trajet')), findsWidgets);
    });
  });
}
