import 'dart:io';

import 'package:cargo/core/i18n/choix_langue.dart';
import 'package:cargo/core/i18n/langue.dart';
import 'package:cargo/core/i18n/traductions.dart';
import 'package:flutter/material.dart';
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
      expect(tr('Demandes'), 'الطلبات');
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
        builder: (_, enfant) => Retraduire(child: enfant!),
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

    testWidgets('en arabe, l\'écran passe de droite à gauche', (t) async {
      await t.pumpWidget(app(const Scaffold(body: TuileLangue())));
      await t.tap(find.byKey(const Key('tuile-langue')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('langue-ar')));
      await t.pumpAndSettle();

      final sens = Directionality.of(t.element(find.byType(TuileLangue)));
      expect(sens, TextDirection.rtl);
      expect(find.text('اللغة'), findsOneWidget);
    });
  });
}

class _Titre extends StatelessWidget {
  const _Titre();

  @override
  Widget build(BuildContext context) => Text(tr('Demandes'));
}
