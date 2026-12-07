import 'dart:io';

import 'package:cargo/core/i18n/choix_langue.dart';
import 'package:cargo/core/i18n/langue.dart';
import 'package:cargo/core/i18n/traductions.dart';
import 'package:cargo/features/trajets/barre_onglets.dart';
import 'package:cargo/features/trajets/mode_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Textes traduits indirectement (tr(variable)) : à garder dans traductions.dart.
const clesIndirectes = [
  'Accueil', 'Offres', 'Demandes', 'Profil', // barre d'onglets
  'prénom', 'nom', // validateurs
  'de la CIN', 'du permis', 'Recto', 'Verso', // vérification
  'Photo du recto', 'Photo du verso',
  'Mauvais', 'Passable', 'Bien', 'Très bien', 'Excellent', // notation
];

/// Tous les tr('…') écrits en clair dans lib/ (hors commentaires).
Set<String> clesDuCode() {
  final re = RegExp(
    r'''\btr\(\s*(?:'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)")''',
  );
  final cles = <String>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    final code = f
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    for (final m in re.allMatches(code)) {
      cles.add(
        (m[1] ?? m[2]!).replaceAllMapped(RegExp(r'''\\(['"])'''), (x) => x[1]!),
      );
    }
  }
  return cles;
}

/// Fichiers sans texte d'interface (données de démo, écrans d'aperçu pour les développeurs).
const fichiersSansInterface = [
  'demandes/donnees_fictives.dart',
  'demandes/apercu.dart',
  'core/i18n/',
];

/// Textes affichés tels quels dans toutes les langues (marque, exemples de noms).
const textesUniversels = {'CarGo', 'OpenStreetMap', 'Adem', 'Youssfi'};

/// Textes français affichés à l'écran sans passer par tr() : Text('…'), label: '…',
/// tooltip: '…', return '…', a ? '…' : '…'… (heuristique : sert de filet de sécurité).
List<String> textesSansTr() {
  const lit = r'''(?:'((?:[^'\\n]|\.)*)'|"((?:[^"\\n]|\.)*)")''';
  final contextes = [
    RegExp(
      r'(?:\bText\(|\b(?:label|tooltip|hintText|labelText|barrierLabel|message|semanticsLabel|texte|titre|sousTitre|title|content):|\breturn\b|\?)\s*' +
          lit,
    ),
    RegExp(r'\?\s*' + lit.replaceAll('((', '(?:(') + r'\s*:\s*' + lit),
  ];
  final appelsTr = RegExp(r'\btr\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)');
  final ignoree = RegExp(r'^\s*(//|import |export )|debugPrint');
  final resultat = <String>[];
  for (final f in Directory('lib').listSync(recursive: true)) {
    final chemin = f.path.replaceAll(r'\', '/');
    if (f is! File || !chemin.endsWith('.dart')) continue;
    if (fichiersSansInterface.any(chemin.contains)) continue;
    final code = f
        .readAsStringSync()
        .replaceAll(appelsTr, 'tr()')
        .split('\n')
        .map((l) => ignoree.hasMatch(l) ? '' : l)
        .join('\n');
    for (final re in contextes) {
      for (final m in re.allMatches(code)) {
        final s = m[1] ?? m[2] ?? '';
        final visible = s.replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), ' ').trim();
        if (!RegExp('[A-Za-zÀ-ÿ]{3,}').hasMatch(visible)) continue;
        if (textesUniversels.contains(visible)) continue;
        if (RegExp(r'[(){}=?/$]').hasMatch(visible)) continue;
        if (RegExp(r'^([a-z]+[A-Z]\w*|[a-z_.-]+)$').hasMatch(visible)) continue;
        final ligne = code.substring(0, m.start).split('\n').length;
        resultat.add('${chemin.substring(4)}:$ligne  $s');
      }
    }
  }
  return resultat;
}

Set<String> valeurs(String texte) =>
    RegExp(r'\{(\w+)\}').allMatches(texte).map((m) => m[1]!).toSet();

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    langueApp.value = Langue.francais;
  });
  tearDown(() => langueApp.value = Langue.francais);

  group('Dictionnaire', () {
    test('chaque texte de l\'app a sa traduction anglaise et arabe', () {
      final cles = clesDuCode();
      expect(cles.length, greaterThan(100));
      final manquantes = [
        ...cles,
        ...clesIndirectes,
      ].where((c) => !traductions.containsKey(c)).toList();
      expect(manquantes, isEmpty, reason: 'À ajouter dans traductions.dart');
    });

    test('aucun texte affiché sans tr() (nouvelles pages comprises)', () {
      expect(textesSansTr(), isEmpty, reason: 'Entourer ces textes de tr(…)');
    });

    test('les {valeurs} sont gardées dans les trois langues', () {
      traductions.forEach((fr, t) {
        expect(valeurs(t.$1), valeurs(fr), reason: 'anglais : $fr');
        expect(valeurs(t.$2), valeurs(fr), reason: 'arabe : $fr');
      });
    });
  });

  group('tr()', () {
    test('français par défaut, puis anglais et arabe', () {
      expect(tr('Demandes'), 'Demandes');
      langueApp.value = Langue.anglais;
      expect(tr('Demandes'), 'Requests');
      langueApp.value = Langue.arabe;
      expect(tr('Demandes'), '$debutDroiteAGaucheالطلبات$finDroiteAGauche');
    });

    test('en arabe, chaque texte est isolé de droite à gauche', () {
      expect(debutDroiteAGauche.codeUnitAt(0), 0x2067);
      expect(finDroiteAGauche.codeUnitAt(0), 0x2069);
      langueApp.value = Langue.arabe;
      expect(tr('il y a {n} min', {'n': 5}), startsWith(debutDroiteAGauche));
      expect(tr('il y a {n} min', {'n': 5}), endsWith(finDroiteAGauche));
      // Pas de marque en français, en anglais, ni sur un texte non traduit.
      expect(tr('Texte pas encore traduit'), 'Texte pas encore traduit');
      langueApp.value = Langue.anglais;
      expect(tr('Demandes'), 'Requests');
    });

    test('remplace les {valeurs}', () {
      expect(tr('il y a {n} min', {'n': 5}), 'il y a 5 min');
      langueApp.value = Langue.anglais;
      expect(tr('il y a {n} min', {'n': 5}), '5 min ago');
    });

    test('un texte inconnu reste en français', () {
      langueApp.value = Langue.anglais;
      expect(tr('Texte pas encore traduit'), 'Texte pas encore traduit');
    });

    test('le choix est retenu pour la prochaine ouverture', () async {
      await changerLangue(Langue.arabe);
      langueApp.value = Langue.francais;
      await chargerLangue();
      expect(langueApp.value, Langue.arabe);
    });
  });

  group('Choix de la langue', () {
    setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

    Widget app(Widget ecran) => ValueListenableBuilder(
      valueListenable: langueApp,
      builder: (_, langue, _) => MaterialApp(
        locale: langue.locale,
        supportedLocales: [for (final l in Langue.values) l.locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: cadreLangue,
        home: ecran,
      ),
    );

    testWidgets('choisir English traduit l\'écran déjà affiché', (t) async {
      await t.pumpWidget(
        app(
          Scaffold(
            body: Column(
              children: [
                const BoutonLangue(),
                // Widget const : doit quand même être retraduit.
                const _Titre(),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Demandes'), findsOneWidget);

      await t.tap(find.byKey(const Key('bouton-langue')));
      await t.pumpAndSettle();
      expect(find.text('English'), findsOneWidget);
      expect(find.text('العربية'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('langue-en')));
      await t.pumpAndSettle();
      expect(langueApp.value, Langue.anglais);
      expect(find.text('Requests'), findsOneWidget);
      expect(find.text('Demandes'), findsNothing);
    });

    testWidgets(
      'en arabe, le texte est traduit mais l\'écran ne s\'inverse pas',
      (t) async {
        await t.pumpWidget(
          app(
            Scaffold(
              body: Column(
                children: [
                  const TuileLangue(),
                  Row(
                    children: [
                      const SizedBox(key: Key('gauche'), width: 50, height: 20),
                      const Spacer(),
                      const SizedBox(key: Key('droite'), width: 50, height: 20),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await t.tap(find.byKey(const Key('tuile-langue')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('langue-ar')));
        await t.pumpAndSettle();

        expect(find.textContaining('اللغة'), findsOneWidget);
        final sens = Directionality.of(t.element(find.byType(TuileLangue)));
        expect(sens, TextDirection.ltr);
        expect(
          t.getCenter(find.byKey(const Key('gauche'))).dx,
          lessThan(t.getCenter(find.byKey(const Key('droite'))).dx),
        );
      },
    );

    testWidgets(
      'en arabe, une phrase avec « CarGo » se lit de droite à gauche',
      (t) async {
        langueApp.value = Langue.arabe;
        // « لا يمكن لـ CarGo الوصول إلى موقعك… » : « لا » (1er mot) doit être
        // à droite de « CarGo », même si l'écran reste de gauche à droite.
        final texte = tr(
          "CarGo n'a pas accès à votre position. Autorisez-la pour l'utiliser comme départ.",
        );
        await t.pumpWidget(
          app(
            Center(
              child: SizedBox(
                width: 4000,
                child: Text(texte, key: const Key('phrase'), softWrap: false),
              ),
            ),
          ),
        );
        final p = t.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byKey(const Key('phrase')),
            matching: find.byType(RichText),
          ),
        );
        double gauche(String mot) {
          final i = texte.indexOf(mot);
          return p
              .getBoxesForSelection(
                TextSelection(baseOffset: i, extentOffset: i + mot.length),
              )
              .first
              .left;
        }

        expect(gauche('لا'), greaterThan(gauche('CarGo')));
        expect(gauche('CarGo'), greaterThan(gauche('الوصول')));
      },
    );

    testWidgets('en arabe, la barre du bas garde Profil à droite', (t) async {
      langueApp.value = Langue.arabe;
      await t.pumpWidget(
        app(
          Scaffold(
            bottomNavigationBar: BarreOnglets(
              mode: ValueNotifier(ModeAccueil.chercher),
              indexActif: 0,
              onChoisir: (_) {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      double x(String cle) => t.getCenter(find.byKey(Key('onglet-$cle'))).dx;
      expect(x('accueil'), lessThan(x('offres')));
      expect(x('offres'), lessThan(x('profil')));
    });
  });
}

class _Titre extends StatelessWidget {
  const _Titre();

  @override
  Widget build(BuildContext context) => Text(tr('Demandes'));
}
