import 'dart:async';

import 'package:cargo/core/router/app_router.dart';
import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/trajets/accueil_page.dart';
import 'package:cargo/features/trajets/adresse.dart';
import 'package:cargo/features/trajets/itineraire.dart';
import 'package:cargo/features/trajets/position.dart';
import 'package:cargo/features/trajets/recherche_lieu.dart';
import 'package:cargo/features/trajets/serveur_trajets.dart';
import 'package:cargo/models/lieu.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';
import 'package:cargo/features/trajets/credit_carte.dart';

/// Itinéraire routier simulé (pas d'appel réseau dans les tests).
const itineraireTest = Itineraire(
  points: [
    LatLng(36.8380, 10.1520),
    LatLng(36.8400, 10.2100),
    LatLng(36.8441, 10.2752),
  ],
  distanceMetres: 12430,
  dureeSecondes: 1080,
);

/// Lieu renvoyé par la fausse page Carte.
const lieuCarte = Lieu(
  adresse: 'Rue de Marseille, Tunis',
  latitude: 36.80,
  longitude: 10.18,
);

/// Monte l'écran Accueil (sans tuiles de carte) avec de fausses pages Offres et Carte.
/// [verifie] : réponse simulée de la garde « identité vérifiée » avant de publier.
/// [itineraire] : faux service d'itinéraire (par défaut : aucune route trouvée).
/// [recherche] : faux service de recherche d'adresse (par défaut : aucun résultat).
/// [mode] : mode Chercher / Publier partagé avec la barre du bas (par défaut : un neuf, en Chercher).
/// [publier] : faux envoi au serveur (par défaut : réussi).
/// [localiser] : faux GPS (par défaut : position refusée) ; [adresse] : faux nom d'un point.
Future<void> monterAccueil(
  WidgetTester tester, {
  bool verifie = true,
  ChargeurItineraire? itineraire,
  ChercheurLieux? recherche,
  ValueNotifier<ModeAccueil>? mode,
  PublieurTrajet? publier,
  Localisateur? localiser,
  ChercheurAdresse? adresse,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: Routes.accueil,
    routes: [
      GoRoute(
        path: Routes.accueil,
        builder: (_, _) => AccueilPage(
          afficherCarte: false,
          verifierIdentite: (_) async => verifie,
          chargerItineraire: itineraire ?? (_, _) async => null,
          chercherLieux: recherche ?? (_) async => const [],
          publierTrajet:
              publier ??
              ({
                required depart,
                required arrivee,
                required dateHeure,
                required places,
                required prix,
              }) async => 'trajet-test',
          localiser:
              localiser ??
              () async =>
                  throw const PositionIndisponible(ProblemePosition.refusee),
          chercherAdresse: adresse ?? (_) async => null,
          mode: mode ?? ValueNotifier(ModeAccueil.chercher),
        ),
      ),
      GoRoute(
        path: Routes.offres,
        builder: (_, s) => Text('Offres ${s.uri.queryParameters['filtre']}'),
      ),
      GoRoute(
        path: Routes.carte,
        builder: (context, s) => Scaffold(
          body: TextButton(
            onPressed: () => context.pop(lieuCarte),
            child: Text(
              'Fausse carte ${s.uri.queryParameters['pour'] ?? 'depart'}',
            ),
          ),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(theme: CargoTheme.dark, routerConfig: router),
  );
  await tester.pumpAndSettle();
}

/// Texte affiché dans un champ Départ / Arrivée.
String texteDuChamp(WidgetTester tester, String champ) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(champ)),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// Touche le champ puis la suggestion [adresse] (liste juste sous les champs).
Future<void> choisir(WidgetTester tester, String champ, String adresse) async {
  await tester.tap(find.byKey(Key(champ)));
  await tester.pumpAndSettle();
  await toucher(tester, find.byKey(Key('suggestion-$adresse')));
}

/// Comme [choisir], mais sans `pumpAndSettle` : utile quand un indicateur de calcul tourne.
Future<void> choisirPendantCalcul(
  WidgetTester tester,
  String champ,
  String adresse,
) async {
  const anim = Duration(milliseconds: 500);
  final suggestion = find.byKey(Key('suggestion-$adresse'));
  await tester.tap(find.byKey(Key(champ)));
  await tester.pump();
  await tester.pump(anim);
  await tester.ensureVisible(suggestion);
  await tester.pump(anim);
  await tester.tap(suggestion);
  await tester.pump();
  await tester.pump(anim);
}

Future<void> toucher(WidgetTester tester, Finder f) async {
  // La fiche est une liste paresseuse : défiler jusqu'à l'élément s'il n'est pas encore construit.
  final fiche = find
      .descendant(
        of: find.byType(DraggableScrollableSheet),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(f, 100, scrollable: fiche);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Trajet reçu par le faux serveur lors d'une publication.
typedef TrajetEnvoye = ({
  Lieu depart,
  Lieu arrivee,
  DateTime dateHeure,
  int places,
  double prix,
});

void main() {
  setUp(() {
    rechercheCourante.value = null;
    offresModifiees.value = 0;
  });

  testWidgets('Mode « Chercher » par défaut, sans prix ni places', (
    tester,
  ) async {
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

  testWidgets(
    'Choisir départ et arrivée puis chercher ouvre « Pour mon trajet »',
    (tester) async {
      await monterAccueil(tester);

      await choisir(tester, 'champ-depart', 'Ariana Centre');
      await choisir(tester, 'champ-arrivee', "SUP'COM, Ariana");
      expect(texteDuChamp(tester, 'champ-depart'), 'Ariana Centre');

      await toucher(tester, find.text('Chercher un trajet'));

      expect(find.text('Offres monTrajet'), findsOneWidget);
      // Les Offres « Pour mon trajet » cherchent sur le serveur avec ces lieux.
      expect(rechercheCourante.value?.depart.adresse, 'Ariana Centre');
      expect(rechercheCourante.value?.arrivee.adresse, "SUP'COM, Ariana");
    },
  );

  testWidgets('Chercher / Publier est partagé avec la barre du bas', (
    tester,
  ) async {
    final mode = ValueNotifier(ModeAccueil.chercher);
    await monterAccueil(tester, mode: mode);

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    expect(mode.value, ModeAccueil.publier);

    await tester.tap(find.text('Chercher'));
    await tester.pumpAndSettle();
    expect(mode.value, ModeAccueil.chercher);
  });

  testWidgets("L'Accueil suit le mode partagé (ex. retour sur l'onglet)", (
    tester,
  ) async {
    final mode = ValueNotifier(ModeAccueil.publier);
    await monterAccueil(tester, mode: mode);
    expect(find.text('Proposez un trajet'), findsOneWidget);

    mode.value = ModeAccueil.chercher;
    await tester.pumpAndSettle();
    expect(find.text('Où allez-vous ?'), findsOneWidget);
  });

  testWidgets('Pas de bouton rond « Inverser » sur les champs', (tester) async {
    await monterAccueil(tester);

    expect(find.byTooltip('Inverser'), findsNothing);
    expect(find.byIcon(Icons.swap_vert), findsNothing);
  });

  testWidgets('Mode « Publier » : places réglables, trajet envoyé au serveur', (
    tester,
  ) async {
    final envois = <TrajetEnvoye>[];
    await monterAccueil(
      tester,
      publier:
          ({
            required depart,
            required arrivee,
            required dateHeure,
            required places,
            required prix,
          }) async {
            envois.add((
              depart: depart,
              arrivee: arrivee,
              dateHeure: dateHeure,
              places: places,
              prix: prix,
            ));
            return 'trajet-1';
          },
    );

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    expect(find.text('Proposez un trajet'), findsOneWidget);
    expect(find.text('3 places'), findsOneWidget);

    await toucher(tester, find.byTooltip('Plus de places'));
    expect(find.text('4 places'), findsOneWidget);

    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    await toucher(tester, find.text('Publier le trajet'));

    expect(envois, hasLength(1));
    expect(envois.single.depart.adresse, 'El Manar');
    expect(envois.single.arrivee.adresse, 'Les Berges du Lac 2');
    expect(envois.single.places, 4);
    expect(envois.single.prix, 5);
    expect(envois.single.dateHeure.isAfter(DateTime.now()), isTrue);
    expect(
      find.text('Trajet publié : El Manar → Les Berges du Lac 2'),
      findsOneWidget,
    );
    expect(offresModifiees.value, 1, reason: 'les Offres se rechargent');
  });

  testWidgets('Publier : prix trop élevé refusé avant tout envoi', (
    tester,
  ) async {
    var appels = 0;
    await monterAccueil(
      tester,
      publier:
          ({
            required depart,
            required arrivee,
            required dateHeure,
            required places,
            required prix,
          }) async {
            appels++;
            return 'trajet-1';
          },
    );

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    await tester.enterText(find.byKey(const Key('champ-prix')), '500');
    await toucher(tester, find.text('Publier le trajet'));

    expect(
      find.text('Le prix par place doit être entre 0 et 200 DT.'),
      findsOneWidget,
    );
    expect(appels, 0);
  });

  testWidgets('Publier : erreur du serveur affichée, rien de publié', (
    tester,
  ) async {
    await monterAccueil(
      tester,
      publier:
          ({
            required depart,
            required arrivee,
            required dateHeure,
            required places,
            required prix,
          }) async => throw FirebaseFunctionsException(
            code: 'unavailable',
            message: 'hors ligne',
          ),
    );

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    await toucher(tester, find.text('Publier le trajet'));

    expect(
      find.text(
        'Le serveur ne répond pas. Vérifiez votre connexion et réessayez.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Trajet publié'), findsNothing);
    expect(offresModifiees.value, 0);
  });

  testWidgets('Publier : un seul envoi même si on touche deux fois', (
    tester,
  ) async {
    final reponse = Completer<String>();
    var appels = 0;
    await monterAccueil(
      tester,
      publier:
          ({
            required depart,
            required arrivee,
            required dateHeure,
            required places,
            required prix,
          }) {
            appels++;
            return reponse.future;
          },
    );

    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    await choisir(tester, 'champ-depart', 'El Manar');
    await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
    final bouton = find.text('Publier le trajet');
    await tester.scrollUntilVisible(
      bouton,
      100,
      scrollable: find
          .descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(bouton);
    await tester.pumpAndSettle();
    final position = tester.getCenter(bouton);
    await tester.tapAt(position);
    await tester.pump();
    await tester.tapAt(position);
    await tester.pump();

    expect(appels, 1);
    reponse.complete('trajet-1');
    await tester.pumpAndSettle();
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
    expect(offresModifiees.value, 0);
  });

  group('Ma position (GPS)', () {
    const ici = LatLng(36.8920, 10.1875);

    testWidgets('« Ma position » en tête des suggestions du départ seulement', (
      tester,
    ) async {
      await monterAccueil(tester);

      await tester.tap(find.byKey(const Key('champ-depart')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('suggestion-ma-position')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('suggestion-ma-position'))).dy,
        lessThan(tester.getTopLeft(find.text('Lieux proposés')).dy),
      );

      // En tapant un nom, elle laisse la place aux résultats.
      await tester.enterText(find.byKey(const Key('champ-depart')), 'Ari');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('suggestion-ma-position')), findsNothing);

      await tester.tap(find.byKey(const Key('champ-arrivee')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('suggestion-ma-position')), findsNothing);
    });

    testWidgets(
      "Choisir « Ma position » : départ = nom réel du lieu, puis on passe à l'arrivée",
      (tester) async {
        LatLng? pointNomme;
        await monterAccueil(
          tester,
          localiser: () async => ici,
          adresse: (p) async {
            pointNomme = p;
            return "Rue de l'Université, Ariana";
          },
        );

        await choisir(tester, 'champ-depart', 'ma-position');

        expect(pointNomme, ici);
        expect(
          texteDuChamp(tester, 'champ-depart'),
          "Rue de l'Université, Ariana",
        );
        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          'arrivee',
          reason: "l'arrivée manque : on enchaîne dessus",
        );
      },
    );

    testWidgets('Sans nom trouvé : le départ garde les coordonnées', (
      tester,
    ) async {
      await monterAccueil(tester, localiser: () async => ici);

      await choisir(tester, 'champ-depart', 'ma-position');

      expect(
        texteDuChamp(tester, 'champ-depart'),
        'Point sur la carte (36.8920, 10.1875)',
      );
    });

    testWidgets('Position refusée : message clair, départ toujours vide', (
      tester,
    ) async {
      await monterAccueil(tester);

      await choisir(tester, 'champ-depart', 'ma-position');

      expect(
        find.text(
          "CarGo n'a pas accès à votre position. Autorisez-la pour l'utiliser comme départ.",
        ),
        findsOneWidget,
      );
      expect(texteDuChamp(tester, 'champ-depart'), isEmpty);
    });

    testWidgets('GPS coupé : message avec un bouton « Réglages »', (
      tester,
    ) async {
      await monterAccueil(
        tester,
        localiser: () async =>
            throw const PositionIndisponible(ProblemePosition.serviceDesactive),
      );

      await choisir(tester, 'champ-depart', 'ma-position');

      expect(
        find.text(
          'Activez la localisation de votre téléphone pour utiliser votre position.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(SnackBarAction, 'Réglages'), findsOneWidget);
    });

    testWidgets('Pendant la localisation : indicateur, un seul appel au GPS', (
      tester,
    ) async {
      final reponse = Completer<LatLng>();
      var appels = 0;
      // 1er appel : démarrage de l'écran (refusé) ; les suivants : « Ma position ».
      await monterAccueil(
        tester,
        localiser: () {
          appels++;
          if (appels == 1) {
            return Future.error(
              const PositionIndisponible(ProblemePosition.refusee),
            );
          }
          return reponse.future;
        },
      );

      await tester.tap(find.byKey(const Key('champ-depart')));
      await tester.pumpAndSettle();
      final ligne = find.byKey(const Key('suggestion-ma-position'));
      await tester.ensureVisible(ligne);
      await tester.pumpAndSettle();
      await tester.tap(ligne);
      await tester.pump();
      expect(find.text('Localisation en cours…'), findsOneWidget);
      await tester.tap(ligne, warnIfMissed: false);
      await tester.pump();

      expect(appels, 2);
      reponse.complete(ici);
      await tester.pumpAndSettle();
      expect(
        texteDuChamp(tester, 'champ-depart'),
        'Point sur la carte (36.8920, 10.1875)',
      );
    });
  });

  group('Saisie des lieux (sans fenêtre)', () {
    testWidgets('Toucher un champ : pas de fenêtre, on écrit directement', (
      tester,
    ) async {
      await monterAccueil(tester);

      await tester.tap(find.byKey(const Key('champ-depart')));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byKey(const Key('suggestions-lieux')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('champ-depart')), 'El');
      await tester.pumpAndSettle();
      expect(texteDuChamp(tester, 'champ-depart'), 'El');
    });

    testWidgets('Les suggestions se filtrent pendant la frappe', (
      tester,
    ) async {
      await monterAccueil(tester);

      await tester.tap(find.byKey(const Key('champ-arrivee')));
      await tester.enterText(find.byKey(const Key('champ-arrivee')), 'lac');
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('suggestion-Les Berges du Lac 2')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('suggestion-La Marsa')), findsNothing);
    });

    testWidgets('Résultats OpenStreetMap proposés après la frappe', (
      tester,
    ) async {
      final demandes = <String>[];
      await monterAccueil(
        tester,
        recherche: (texte) async {
          demandes.add(texte);
          return [lieuCarte];
        },
      );

      await tester.tap(find.byKey(const Key('champ-depart')));
      await tester.enterText(
        find.byKey(const Key('champ-depart')),
        'marseille',
      );
      await tester.pump(
        const Duration(milliseconds: 600),
      ); // attente de fin de frappe
      await tester.pumpAndSettle();

      expect(demandes, ['marseille']);
      await toucher(
        tester,
        find.byKey(const Key('suggestion-Rue de Marseille, Tunis')),
      );
      expect(texteDuChamp(tester, 'champ-depart'), 'Rue de Marseille, Tunis');
    });

    testWidgets(
      "Aucun lieu trouvé : message qui invite à utiliser l'icône carte",
      (tester) async {
        await monterAccueil(tester);

        await tester.tap(find.byKey(const Key('champ-depart')));
        await tester.enterText(find.byKey(const Key('champ-depart')), 'zzzz');
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();

        expect(find.textContaining('Aucun lieu trouvé'), findsOneWidget);
      },
    );

    testWidgets('Valider au clavier choisit la première suggestion', (
      tester,
    ) async {
      await monterAccueil(tester);

      await tester.tap(find.byKey(const Key('champ-depart')));
      await tester.enterText(find.byKey(const Key('champ-depart')), 'marsa');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();

      expect(texteDuChamp(tester, 'champ-depart'), 'La Marsa');
    });

    testWidgets("Après le départ, l'arrivée est prête à être écrite", (
      tester,
    ) async {
      await monterAccueil(tester);

      await choisir(tester, 'champ-depart', 'El Manar');

      final arrivee = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('champ-arrivee')),
          matching: find.byType(EditableText),
        ),
      );
      expect(arrivee.focusNode.hasFocus, isTrue);
    });

    testWidgets('Icône carte visible seulement à droite du champ actif', (
      tester,
    ) async {
      await monterAccueil(tester);
      expect(find.byTooltip('Choisir sur la carte'), findsNothing);

      await tester.tap(find.byKey(const Key('champ-arrivee')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('champ-arrivee')),
          matching: find.byTooltip('Choisir sur la carte'),
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Choisir sur la carte'), findsOneWidget);
    });

    testWidgets(
      "L'icône carte ouvre la carte de l'arrivée et remplit le champ",
      (tester) async {
        await monterAccueil(tester);

        await tester.tap(find.byKey(const Key('champ-arrivee')));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Choisir sur la carte'));
        await tester.pumpAndSettle();
        expect(find.text('Fausse carte arrivee'), findsOneWidget);

        await tester.tap(find.text('Fausse carte arrivee'));
        await tester.pumpAndSettle();
        expect(
          texteDuChamp(tester, 'champ-arrivee'),
          'Rue de Marseille, Tunis',
        );
      },
    );

    testWidgets(
      'Le × vide le champ (curseur gardé) ; il est assez grand pour le doigt',
      (tester) async {
        await monterAccueil(tester);
        await choisir(tester, 'champ-depart', 'El Manar');

        await tester.tap(find.byKey(const Key('champ-depart')));
        await tester.pumpAndSettle();
        final effacer = find.byTooltip('Effacer');
        expect(tester.getSize(effacer).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(effacer).height, greaterThanOrEqualTo(48));

        await tester.tap(effacer);
        await tester.pumpAndSettle();

        expect(texteDuChamp(tester, 'champ-depart'), isEmpty);
        expect(find.byTooltip('Effacer'), findsNothing);
        expect(
          find.byKey(const Key('suggestion-La Marsa')),
          findsOneWidget,
        ); // on peut écrire un autre lieu
      },
    );

    testWidgets(
      'Après le ×, sortir du champ le laisse vide : le lieu est vraiment supprimé',
      (tester) async {
        await monterAccueil(tester, itineraire: (_, _) async => itineraireTest);
        await choisir(tester, 'champ-depart', 'El Manar');
        await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');
        expect(find.byKey(const Key('resume-itineraire')), findsOneWidget);

        await tester.tap(find.byKey(const Key('champ-depart')));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Effacer'));
        await tester.pumpAndSettle();
        await toucher(
          tester,
          find.text('Chercher un trajet'),
        ); // toucher ailleurs ferme la saisie

        expect(texteDuChamp(tester, 'champ-depart'), isEmpty);
        expect(texteDuChamp(tester, 'champ-arrivee'), 'Les Berges du Lac 2');
        expect(
          find.byKey(const Key('resume-itineraire')),
          findsNothing,
        ); // plus de trajet sur la carte
        expect(
          find.text('Choisissez un départ et une arrivée.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Vider le champ à la main puis sortir supprime aussi le lieu', (
      tester,
    ) async {
      await monterAccueil(tester);
      await choisir(tester, 'champ-depart', 'El Manar');

      await tester.tap(find.byKey(const Key('champ-depart')));
      await tester.enterText(find.byKey(const Key('champ-depart')), '');
      await tester.pumpAndSettle();
      await toucher(tester, find.text('Chercher un trajet'));

      expect(texteDuChamp(tester, 'champ-depart'), isEmpty);
    });

    testWidgets('Quitter le champ sans choisir remet le lieu déjà choisi', (
      tester,
    ) async {
      await monterAccueil(tester);
      await choisir(tester, 'champ-depart', 'El Manar');

      await tester.tap(find.byKey(const Key('champ-depart')));
      await tester.enterText(find.byKey(const Key('champ-depart')), 'xyz');
      await tester.pumpAndSettle();
      await toucher(
        tester,
        find.text('Chercher un trajet'),
      ); // toucher ailleurs ferme la saisie
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(texteDuChamp(tester, 'champ-depart'), 'El Manar');
      expect(find.byKey(const Key('suggestions-lieux')), findsNothing);
    });
  });

  group('Itinéraire réel', () {
    testWidgets(
      'Pas de calcul tant que départ et arrivée ne sont pas choisis',
      (tester) async {
        var appels = 0;
        await monterAccueil(
          tester,
          itineraire: (_, _) async {
            appels++;
            return itineraireTest;
          },
        );

        await choisir(tester, 'champ-depart', 'El Manar');

        expect(appels, 0);
        expect(find.byKey(const Key('resume-itineraire')), findsNothing);
      },
    );

    testWidgets(
      'Départ + arrivée : calcule la route et affiche distance et durée',
      (tester) async {
        final demandes = <(String, String)>[];
        await monterAccueil(
          tester,
          itineraire: (d, a) async {
            demandes.add((d.adresse, a.adresse));
            return itineraireTest;
          },
        );

        await choisir(tester, 'champ-depart', 'El Manar');
        await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');

        expect(demandes, [('El Manar', 'Les Berges du Lac 2')]);
        expect(find.text('12,4 km · 18 min'), findsOneWidget);
      },
    );

    testWidgets("Affiche « Calcul de l'itinéraire… » pendant le calcul", (
      tester,
    ) async {
      final reponse = Completer<Itineraire?>();
      await monterAccueil(tester, itineraire: (_, _) => reponse.future);

      await choisir(tester, 'champ-depart', 'El Manar');
      await choisirPendantCalcul(
        tester,
        'champ-arrivee',
        'Les Berges du Lac 2',
      );
      expect(find.text("Calcul de l'itinéraire…"), findsOneWidget);

      reponse.complete(itineraireTest);
      await tester.pumpAndSettle();
      expect(find.text('12,4 km · 18 min'), findsOneWidget);
    });

    testWidgets("Route introuvable : message clair (tracé à vol d'oiseau)", (
      tester,
    ) async {
      await monterAccueil(tester, itineraire: (_, _) async => null);

      await choisir(tester, 'champ-depart', 'El Manar');
      await choisir(tester, 'champ-arrivee', 'Les Berges du Lac 2');

      expect(
        find.textContaining('Itinéraire routier indisponible'),
        findsOneWidget,
      );
    });

    testWidgets("Une ancienne réponse lente n'écrase pas la nouvelle route", (
      tester,
    ) async {
      final lente = Completer<Itineraire?>();
      const rapide = Itineraire(
        points: [LatLng(0, 0), LatLng(1, 1)],
        distanceMetres: 850,
        dureeSecondes: 120,
      );
      await monterAccueil(
        tester,
        itineraire: (d, _) =>
            d.adresse == 'El Manar' ? lente.future : Future.value(rapide),
      );

      await choisir(tester, 'champ-depart', 'El Manar');
      await choisirPendantCalcul(
        tester,
        'champ-arrivee',
        'Les Berges du Lac 2',
      ); // demande lente
      await choisirPendantCalcul(
        tester,
        'champ-depart',
        'La Marsa',
      ); // nouvelle demande, rapide
      await tester.pumpAndSettle();
      expect(find.text('850 m · 2 min'), findsOneWidget);

      lente.complete(itineraireTest); // arrive trop tard
      await tester.pumpAndSettle();
      expect(find.text('850 m · 2 min'), findsOneWidget);
      expect(find.text('12,4 km · 18 min'), findsNothing);
    });
  });

  testWidgets(
    'Publier : le bloc des places est un peu plus large que le prix',
    (tester) async {
      await monterAccueil(tester);
      await tester.tap(find.text('Publier'));
      await tester.pumpAndSettle();

      final places = tester.getSize(find.byKey(const Key('bloc-places'))).width;
      final prix = tester.getSize(find.byKey(const Key('champ-prix'))).width;
      expect(places, greaterThan(prix));
      expect(
        places / (places + prix),
        closeTo(flexPlaces / (flexPlaces + flexPrix), 0.01),
      );
    },
  );

  testWidgets('Petit logo CarGo en haut, centré, sans fond', (tester) async {
    await monterAccueil(tester);

    final logo = find.byKey(const Key('logo-accueil'));
    expect(logo, findsOneWidget);
    final rect = tester.getRect(logo);
    expect(rect.top, lessThan(60));
    expect(rect.height, lessThanOrEqualTo(tailleLogoAccueil * 1.5));
    expect(
      rect.center.dx,
      closeTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
        1,
      ),
    );
    // Sans fond : aucun verre ni boîte colorée autour du logo.
    expect(
      find.ancestor(of: logo, matching: find.byType(VerreLiquide)),
      findsNothing,
    );
  });

  testWidgets('Départ et Arrivée marqués du repère de la carte (vert / bleu)', (
    tester,
  ) async {
    await monterAccueil(tester);

    Icon repere(String champ) => tester.widget<Icon>(
      find.descendant(
        of: find.byKey(Key(champ)),
        matching: find.byKey(const ValueKey('repos')),
      ),
    );
    expect(repere('champ-depart').icon, iconeRepere);
    expect(repere('champ-depart').color, CargoColors.go);
    expect(repere('champ-arrivee').icon, iconeRepere);
    expect(repere('champ-arrivee').color, CargoColors.blue);
    expect(find.text('🚩'), findsNothing);
    expect(find.text('🏁'), findsNothing);
  });

  group('Hauteur de la fiche', () {
    /// Haut de la fiche à l'écran (le bloc de verre flouté qu'elle contient).
    double hautFiche(WidgetTester tester) => tester
        .getRect(
          find
              .descendant(
                of: find.byType(DraggableScrollableSheet),
                matching: find.byWidgetPredicate(
                  (w) => w is VerreLiquide && w.flou > 0,
                ),
              )
              .first,
        )
        .top;

    Rect cadreFiche(WidgetTester tester) => tester.getRect(
      find
          .descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byWidgetPredicate(
              (w) => w is VerreLiquide && w.flou > 0,
            ),
          )
          .first,
    );

    testWidgets(
      'Publier : la fiche s’ouvre un peu plus et montre tout sans défiler',
      (tester) async {
        await monterAccueil(tester);
        final reposChercher = hautFiche(tester);

        await tester.tap(find.text('Publier'));
        await tester.pumpAndSettle();

        expect(hautFiche(tester), lessThan(reposChercher - 50));
        // Le bouton « Publier le trajet » est entièrement dans la fiche, sans défiler.
        final bouton = tester.getRect(find.text('Publier le trajet'));
        expect(bouton.bottom, lessThanOrEqualTo(cadreFiche(tester).bottom));
        final liste = tester.widget<ListView>(
          find.descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(ListView),
          ),
        );
        expect(liste.controller!.offset, 0);
      },
    );

    for (final publier in [false, true]) {
      final bouton = publier ? 'Publier le trajet' : 'Chercher un trajet';
      testWidgets(
        '${publier ? 'Publier' : 'Chercher'} : la fiche grandit avec la durée du trajet, '
        'le bouton reste visible sans défiler',
        (tester) async {
          await monterAccueil(
            tester,
            itineraire: (_, _) async => itineraireTest,
          );
          if (publier) {
            await tester.tap(find.text('Publier'));
            await tester.pumpAndSettle();
          }
          final reposSansTrajet = hautFiche(tester);

          await choisir(tester, 'champ-depart', 'Ariana Centre');
          await choisir(tester, 'champ-arrivee', "SUP'COM, Ariana");
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          // Revenir en haut de la liste, comme au repos.
          final liste = tester.widget<ListView>(
            find.descendant(
              of: find.byType(DraggableScrollableSheet),
              matching: find.byType(ListView),
            ),
          );
          liste.controller!.jumpTo(0);
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('resume-itineraire')), findsOneWidget);
          expect(hautFiche(tester), lessThan(reposSansTrajet - 20));
          expect(
            tester.getRect(find.text(bouton)).bottom,
            lessThanOrEqualTo(cadreFiche(tester).bottom),
          );
          // Tout tient : la liste n'a rien à faire défiler.
          final position = tester
              .state<ScrollableState>(
                find
                    .descendant(
                      of: find.byType(DraggableScrollableSheet),
                      matching: find.byType(Scrollable),
                    )
                    .first,
              )
              .position;
          expect(position.maxScrollExtent, lessThan(1));
        },
      );
    }

    testWidgets('Publier : toujours bloquée à sa hauteur quand on la tire', (
      tester,
    ) async {
      await monterAccueil(tester);
      await tester.tap(find.text('Publier'));
      await tester.pumpAndSettle();
      final repos = hautFiche(tester);

      await tester.drag(find.text('Proposez un trajet'), const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(hautFiche(tester), closeTo(repos, 1));
    });

    testWidgets('Revenir à Chercher : la fiche reprend sa hauteur', (
      tester,
    ) async {
      await monterAccueil(tester);
      final reposChercher = hautFiche(tester);

      await tester.tap(find.text('Publier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chercher'));
      await tester.pumpAndSettle();

      expect(hautFiche(tester), closeTo(reposChercher, 1));
    });

    testWidgets('Tirée vers le haut, elle ne dépasse pas sa hauteur de repos', (
      tester,
    ) async {
      await monterAccueil(tester);
      final repos = hautFiche(tester);

      await tester.drag(find.text('Où allez-vous ?'), const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(hautFiche(tester), closeTo(repos, 1));
    });

    testWidgets(
      "Se déplie pendant la saisie d'un lieu, puis revient au repos",
      (tester) async {
        await monterAccueil(tester);
        final repos = hautFiche(tester);

        await tester.tap(find.byKey(const Key('champ-depart')));
        await tester.pumpAndSettle();
        expect(hautFiche(tester), lessThan(repos - 100));

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        expect(hautFiche(tester), closeTo(repos, 1));

        // Revenue au repos, elle est de nouveau bloquée à cette hauteur.
        await tester.drag(find.text('Où allez-vous ?'), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(hautFiche(tester), closeTo(repos, 1));
      },
    );
  });

  testWidgets(
    'Verre liquide : la fiche est en verre flouté au-dessus de la carte',
    (tester) async {
      await monterAccueil(tester);

      final fiche = find.ancestor(
        of: find.text('Où allez-vous ?'),
        matching: find.byWidgetPredicate(
          (w) => w is VerreLiquide && w.flou > 0,
        ),
      );
      expect(fiche, findsOneWidget);
      expect(
        find.descendant(of: fiche, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
    },
  );

  group('Verre liquide (maquette)', () {
    Finder verre(bool Function(VerreLiquide v) test) =>
        find.byWidgetPredicate((w) => w is VerreLiquide && test(w));

    testWidgets('La fiche flotte : 4 coins arrondis et une marge autour', (
      tester,
    ) async {
      await monterAccueil(tester);

      final fiche = find.ancestor(
        of: find.text('Où allez-vous ?'),
        matching: verre((v) => v.flou > 0),
      );
      final v = tester.widget<VerreLiquide>(fiche);
      expect(v.borderRadius.bottomLeft.x, greaterThan(0));
      expect(v.borderRadius.topRight.x, greaterThan(0));
      expect(tester.getRect(fiche).left, greaterThan(0));
    });

    testWidgets(
      'Chercher / Publier : capsule de verre clair sous le choix, sans icônes',
      (tester) async {
        await monterAccueil(tester);

        final capsule = find.byKey(const Key('capsule-mode'));
        expect(
          find.descendant(
            of: capsule,
            matching: verre((v) => v.teinte == TeinteVerre.clair),
          ),
          findsOneWidget,
        );
        expect(
          tester.getCenter(capsule).dx,
          closeTo(tester.getCenter(find.text('Chercher')).dx, 2),
        );
        expect(find.byIcon(Icons.add_road), findsNothing);

        await tester.tap(find.text('Publier'));
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(capsule).dx,
          closeTo(tester.getCenter(find.text('Publier')).dx, 2),
        );
      },
    );

    testWidgets(
      'Départ et Arrivée dans un seul bloc, étiquettes en majuscules',
      (tester) async {
        await monterAccueil(tester);

        final bloc = find.byKey(const Key('bloc-lieux'));
        expect(
          find.descendant(
            of: bloc,
            matching: find.byKey(const Key('champ-depart')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bloc,
            matching: find.byKey(const Key('champ-arrivee')),
          ),
          findsOneWidget,
        );
        expect(find.text('DÉPART'), findsOneWidget);
        expect(find.text('ARRIVÉE'), findsOneWidget);
      },
    );

    testWidgets(
      'Carte sous la barre du bas : la fiche reste au-dessus de la barre',
      (tester) async {
        // La barre du bas (verre) est par-dessus la carte : le Scaffold la signale en marge basse.
        tester.view.padding = const FakeViewPadding(
          bottom: 300,
        ); // 100 px logiques
        addTearDown(tester.view.resetPadding);
        await monterAccueil(tester);

        final fiche = find.ancestor(
          of: find.text('Où allez-vous ?'),
          matching: verre((v) => v.flou > 0),
        );
        expect(
          tester.getRect(fiche).bottom,
          lessThanOrEqualTo(800 - 100 - 12 + 0.5),
        );
      },
    );

    testWidgets('Crédit de la carte en haut à droite, au-dessus de la carte', (
      tester,
    ) async {
      await monterAccueil(tester);

      final credit = find.byType(CreditCarte);
      expect(credit, findsOneWidget);
      expect(tester.getRect(credit).top, lessThan(120));
      expect(tester.getRect(credit).right, greaterThan(300));
    });

    testWidgets('Bouton principal en verre vert', (tester) async {
      await monterAccueil(tester);

      expect(
        find.ancestor(
          of: find.text('Chercher un trajet'),
          matching: verre((v) => v.teinte == TeinteVerre.vert),
        ),
        findsOneWidget,
      );
    });
  });
}
