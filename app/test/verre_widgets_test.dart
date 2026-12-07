import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/core/widgets/cargo_widgets.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';
import 'package:cargo/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> monter(WidgetTester tester, Widget enfant) => tester.pumpWidget(
  MaterialApp(
    theme: CargoTheme.dark,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: enfant),
    ),
  ),
);

Finder verre(Finder contenu, bool Function(VerreLiquide v) test) =>
    find.ancestor(
      of: contenu,
      matching: find.byWidgetPredicate((w) => w is VerreLiquide && test(w)),
    );

Trajet trajetTest({int places = 3, double prix = 3}) => Trajet(
  id: 't1',
  conducteurId: 'c1',
  conducteurNom: 'Sami Trabelsi',
  conducteurNote: 4.8,
  conducteurNbAvis: 32,
  depart: const Lieu(
    adresse: 'Ariana Centre',
    latitude: 36.86,
    longitude: 10.19,
  ),
  arrivee: const Lieu(adresse: "SUP'COM", latitude: 36.89, longitude: 10.18),
  dateHeure: DateTime(2026, 12, 2, 8, 30),
  placesLibres: places,
  prixParPlace: prix,
  statut: StatutTrajet.publie,
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('CargoButton en verre', () {
    testWidgets('Principal : verre vert, toujours un FilledButton qui répond', (
      tester,
    ) async {
      var touche = 0;
      await monter(
        tester,
        CargoButton(label: 'Valider', onPressed: () => touche++),
      );

      expect(
        verre(find.text('Valider'), (v) => v.teinte == TeinteVerre.vert),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsOneWidget);
      await tester.tap(find.text('Valider'));
      expect(touche, 1);
    });

    testWidgets('Contour : verre sombre', (tester) async {
      await monter(
        tester,
        CargoButton(label: 'Annuler', outlined: true, onPressed: () {}),
      );

      expect(
        verre(find.text('Annuler'), (v) => v.teinte == TeinteVerre.sombre),
        findsOneWidget,
      );
    });

    testWidgets('Danger : verre sombre au bord rouge', (tester) async {
      await monter(
        tester,
        CargoButton(label: 'Se déconnecter', danger: true, onPressed: () {}),
      );

      expect(
        verre(find.text('Se déconnecter'), (v) => v.couleurBord != null),
        findsOneWidget,
      );
    });

    testWidgets('Désactivé : reste désactivé', (tester) async {
      await monter(tester, const CargoButton(label: 'Valider'));

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    });
  });

  group('OfferCard en verre', () {
    testWidgets('Carte d’offre en verre sombre, toucher marche', (
      tester,
    ) async {
      var touche = 0;
      await monter(
        tester,
        OfferCard(trajet: trajetTest(), onTap: () => touche++),
      );

      expect(
        verre(
          find.text('Sami Trabelsi'),
          (v) => v.teinte == TeinteVerre.sombre,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Sami Trabelsi'));
      expect(touche, 1);
    });

    testWidgets('Places au pluriel et prix entier', (tester) async {
      await monter(tester, OfferCard(trajet: trajetTest()));

      expect(find.text('3 places · 3 DT'), findsOneWidget);
    });

    testWidgets('1 place au singulier et prix à virgule', (tester) async {
      await monter(tester, OfferCard(trajet: trajetTest(places: 1, prix: 3.5)));

      expect(find.text('1 place · 3,5 DT'), findsOneWidget);
    });

    test('prixTexte : sans zéros inutiles, virgule décimale', () {
      expect(prixTexte(4), '4');
      expect(prixTexte(10), '10');
      expect(prixTexte(3.5), '3,5');
      expect(prixTexte(2.25), '2,25');
      expect(prixTexte(100), '100');
    });

    testWidgets('« Votre offre » : bord vert', (tester) async {
      await monter(tester, OfferCard(trajet: trajetTest(), isMine: true));

      expect(
        verre(find.text('Votre offre'), (v) => v.couleurBord == CargoColors.go),
        findsOneWidget,
      );
    });
  });

  test('Thème : champs et sélecteurs en verre pour tous les écrans', () {
    final theme = CargoTheme.dark;
    expect(theme.inputDecorationTheme.fillColor, CargoColors.verreChamp);
    final selecteur = theme.segmentedButtonTheme.style!;
    expect(selecteur.shape?.resolve({}), isA<StadiumBorder>());
    expect(
      selecteur.side?.resolve({}),
      const BorderSide(color: CargoColors.verreBord),
    );
  });
}
