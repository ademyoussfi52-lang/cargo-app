import 'dart:async';

import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/features/trajets/accueil_page.dart';
import 'package:cargo/features/trajets/itineraire.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

/// Itinéraire routier simulé (pas d'appel réseau dans les tests).
const itineraireTest = Itineraire(
  points: [LatLng(36.8380, 10.1520), LatLng(36.8400, 10.2100), LatLng(36.8441, 10.2752)],
  distanceMetres: 12430,
  dureeSecondes: 1080,
);

/// Monte l'écran Accueil (sans tuiles de carte) avec une fausse page Offres.
/// [verifie] : réponse simulée de la garde « identité vérifiée » avant de publier.
/// [itineraire] : faux service d'itinéraire (par défaut : aucune route trouvée).
Future<void> monterAccueil(WidgetTester tester, {bool verifie = true, ChargeurItineraire? itineraire}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final router = GoRouter(initialLocation: Routes.accueil, routes: [
    GoRoute(
      path: Routes.accueil,
      builder: (_, _) => AccueilPage(
        afficherCarte: false,
        verifierIdentite: (_) async => verifie,
        chargerItineraire: itineraire ?? (_, _) async => null,
      ),
    ),
    GoRoute(path: Routes.offres, builder: (_, s) => Text('Offres ${s.uri.queryParameters['filtre']}')),
  ]);
  await tester.pumpWidget(MaterialApp.router(theme: ThemeData.dark(), routerConfig: router));
  await tester.pumpAndSettle();
}

Future<void> choisir(WidgetTester tester, String champ, String adresse) async {
  await tester.tap(find.byKey(Key(champ)));
  await tester.pumpAndSettle();
  // La liste de la feuille est paresseuse : défiler jusqu'au lieu.
  await tester.scrollUntilVisible(find.text(adresse), 100, scrollable: find.byType(Scrollable).last);
  await tester.tap(find.text(adresse));
  await tester.pumpAndSettle();
}

/// Comme [choisir], mais sans `pumpAndSettle` : utile quand un indicateur de calcul tourne.
Future<void> choisirPendantCalcul(WidgetTester tester, String champ, String adresse) async {
  const anim = Duration(milliseconds: 500);
  await tester.tap(find.byKey(Key(champ)));
  await tester.pump(); // démarre l'animation d'ouverture
  await tester.pump(anim);
  await tester.scrollUntilVisible(find.text(adresse), 100, scrollable: find.byType(Scrollable).last);
  await tester.tap(find.text(adresse));
  await tester.pump();
  await tester.pump(anim);
}

Future<void> toucher(WidgetTester tester, Finder f) async {
  // La fiche est une liste paresseuse : défiler jusqu'à l'élément s'il n'est pas encore construit.
  final fiche = find.descendant(of: find.byType(DraggableScrollableSheet), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(f, 100, scrollable: fiche);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mode « Chercher » par défaut, sans prix ni places', (tester) async {
    await monterAccueil(tester);

    expect(find.text('Où allez-vous ?'), findsOneWidget);
    expect(find.text('Chercher un trajet'), findsOneWidget);
    expect(find.byKey(const Key('champ-prix')), findsNothing);
  });

  testWidgets('Chercher sans lieux affiche une erreur', (tester) async {
    await monterAccueil(tester);

    await toucher(tester, find.text('Chercher un trajet'));

    expect(find.text('Choisissez un départ et une arrivée.'), findsOneWidget);
  });

  testWidgets('Choisir départ et arrivée puis chercher ouvre « Pour mon trajet »', (tester) async {
    await monterAccueil(tester);

    await choisir(tester, 'champ-depart', 'Ariana Centre');
    await choisir(tester, 'champ-arrivee', "SUP'COM, Ariana");
    expect(find.text('Ariana Centre'), findsOneWidget);

    await toucher(tester, find.text('Chercher un trajet'));

    expect(find.text('Offres monTrajet'), findsOneWidget);
  });

  testWidgets('Pas de bouton rond « Inverser » sur les champs', (tester) async {
    await monterAccueil(tester);

    expect(find.byTooltip('Inverser'), findsNothing);
    expect(find.byIcon(Icons.swap_vert), findsNothing);
  });

  testWidgets('Mode « Publier » : places réglables et publication simulée', (tester) async {
    await monterAccueil(tester);

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    expect(find.text('Proposez un trajet'), findsOneWidget);
    expect(find.text('3 places'), findsOneWidget);

    await toucher(tester, find.byTooltip('Plus de places'));
    expect(find.text('4 places'), findsOneWidget);

    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    await toucher(tester, find.text('Publier le trajet'));

    expect(find.textContaining('Trajet publié'), findsOneWidget);
  });

  testWidgets('Publier sans identité vérifiée ne publie pas', (tester) async {
    await monterAccueil(tester, verifie: false);

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    await toucher(tester, find.byTooltip('Plus de places'));
    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    await toucher(tester, find.text('Publier le trajet'));

    expect(find.textContaining('Trajet publié'), findsNothing);
  });

  group('Itinéraire réel', () {
    testWidgets('Pas de calcul tant que départ et arrivée ne sont pas choisis', (tester) async {
      var appels = 0;
      await monterAccueil(tester, itineraire: (_, _) async {
        appels++;
        return itineraireTest;
      });

      await choisir(tester, 'champ-depart', 'El Manar');

      expect(appels, 0);
      expect(find.byKey(const Key('resume-itineraire')), findsNothing);
    });

    testWidgets('Départ + arrivée : calcule la route et affiche distance et durée', (tester) async {
      final demandes = <(String, String)>[];
      await monterAccueil(tester, itineraire: (d, a) async {
        demandes.add((d.adresse, a.adresse));
        return itineraireTest;
      });

      await choisir(tester, 'champ-depart', 'El Manar');
      await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');

      expect(demandes, [('El Manar', 'Les Berges du Lac 2')]);
      expect(find.text('12,4 km · 18 min'), findsOneWidget);
    });

    testWidgets("Affiche « Calcul de l'itinéraire… » pendant le calcul", (tester) async {
      final reponse = Completer<Itineraire?>();
      await monterAccueil(tester, itineraire: (_, _) => reponse.future);

      await choisir(tester, 'champ-depart', 'El Manar');
      await choisirPendantCalcul(tester, 'champ-arrivee', 'Les Berges du Lac 2');
      expect(find.text("Calcul de l'itinéraire…"), findsOneWidget);

      reponse.complete(itineraireTest);
      await tester.pumpAndSettle();
      expect(find.text('12,4 km · 18 min'), findsOneWidget);
    });

    testWidgets("Route introuvable : message clair (tracé à vol d'oiseau)", (tester) async {
      await monterAccueil(tester, itineraire: (_, _) async => null);

      await choisir(tester, 'champ-depart', 'El Manar');
      await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');

      expect(find.textContaining('Itinéraire routier indisponible'), findsOneWidget);
    });

    testWidgets("Une ancienne réponse lente n'écrase pas la nouvelle route", (tester) async {
      final lente = Completer<Itineraire?>();
      const rapide = Itineraire(points: [LatLng(0, 0), LatLng(1, 1)], distanceMetres: 850, dureeSecondes: 120);
      await monterAccueil(tester, itineraire: (d, _) => d.adresse == 'El Manar' ? lente.future : Future.value(rapide));

      await choisir(tester, 'champ-depart', 'El Manar');
      await choisirPendantCalcul(tester, 'champ-arrivee', 'Les Berges du Lac 2'); // demande lente
      await choisirPendantCalcul(tester, 'champ-depart', 'La Marsa'); // nouvelle demande, rapide
      await tester.pumpAndSettle();
      expect(find.text('850 m · 2 min'), findsOneWidget);

      lente.complete(itineraireTest); // arrive trop tard
      await tester.pumpAndSettle();
      expect(find.text('850 m · 2 min'), findsOneWidget);
      expect(find.text('12,4 km · 18 min'), findsNothing);
    });
  });
}
