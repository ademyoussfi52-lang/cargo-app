import 'package:cargo/core/i18n/langue.dart';
import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/menu/historique.dart';
import 'package:cargo/features/menu/historique_page.dart';
import 'package:cargo/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'outils_demandes.dart';

final _maintenant = DateTime(2026, 12, 8, 10, 0);

Trajet _trajet(
  String id, {
  required String depart,
  required String arrivee,
  required DateTime le,
  String conducteur = 'Sami Ben Ali',
  double prix = 4,
}) => Trajet(
  id: id,
  conducteurId: 'c-$id',
  conducteurNom: conducteur,
  conducteurNote: 4.8,
  conducteurNbAvis: 23,
  depart: Lieu(adresse: depart, latitude: 36.8, longitude: 10.18),
  arrivee: Lieu(adresse: arrivee, latitude: 36.89, longitude: 10.19),
  dateHeure: le,
  placesLibres: 1,
  prixParPlace: prix,
  statut: StatutTrajet.publie,
);

Demande _demande(String id, String trajetId, StatutDemande statut) => Demande(
  id: id,
  trajetId: trajetId,
  passagerId: 'moi',
  passagerNom: '',
  date: DateTime(2026, 12, 1, 9),
  statut: statut,
  modePaiement: id == 'd-carte' ? ModePaiement.carte : ModePaiement.especes,
);

final _historique = Historique(
  commePassager: [
    (
      _demande('d-acceptee', 't1', StatutDemande.acceptee),
      _trajet(
        't1',
        depart: 'Ariana',
        arrivee: "SUP'COM",
        le: DateTime(2026, 12, 5, 7, 30),
      ),
    ),
    (
      _demande('d-carte', 't2', StatutDemande.refusee),
      _trajet(
        't2',
        depart: 'La Marsa',
        arrivee: 'Lac 2',
        le: DateTime(2026, 12, 9, 18, 0),
        conducteur: 'Inès Trabelsi',
        prix: 3.5,
      ),
    ),
    (
      _demande('d-attente', 't3', StatutDemande.enAttente),
      _trajet(
        't3',
        depart: 'Tunis',
        arrivee: 'Sousse',
        le: DateTime(2026, 12, 20, 8, 0),
      ),
    ),
  ],
  commeConducteur: [
    TrajetConduit(
      trajet: _trajet(
        't4',
        depart: 'Ben Arous',
        arrivee: 'Lac 2',
        le: DateTime(2026, 12, 12, 7, 30),
      ),
      passagers: const [],
    ),
    TrajetConduit(
      trajet: _trajet(
        't5',
        depart: 'Ariana',
        arrivee: "SUP'COM",
        le: DateTime(2026, 12, 2, 8, 0),
      ),
      passagers: const [
        PassagerDuTrajet(
          id: 'p1',
          nom: 'Youssef Jmail',
          modePaiement: ModePaiement.especes,
        ),
        PassagerDuTrajet(
          id: 'p2',
          nom: 'Adem Youssfi',
          modePaiement: ModePaiement.carte,
        ),
      ],
    ),
  ],
);

Widget _app(ChargeurHistorique chargeur) => MaterialApp(
  theme: CargoTheme.dark,
  home: HistoriquePage(chargeur: chargeur, maintenant: _maintenant),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  tearDown(() => langueApp.value = Langue.francais);

  /// L'onglet « Conducteur » (le mot apparaît aussi dans les cartes).
  final ongletConducteur = find.descendant(
    of: find.byType(SegmentedButton<bool>),
    matching: find.text('Conducteur'),
  );

  Future<void> grandEcran(WidgetTester t) async {
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  group('Historique.fromJson (réponse de monHistorique)', () {
    test('lit les demandes du passager et les trajets du conducteur', () {
      Map<Object?, Object?> trajet(String id) => {
        'id': id,
        'conducteurId': 'c1',
        'conducteurNom': 'Sami Ben Ali',
        'depart': {'adresse': 'Ariana', 'latitude': 36.8, 'longitude': 10.1},
        'arrivee': {'adresse': 'Lac 2', 'latitude': 36.8, 'longitude': 10.2},
        'dateHeure': '2026-12-05T07:30:00.000Z',
        'placesLibres': 1,
        'prixParPlace': 4,
        'statut': 'PUBLIE',
      };
      final h = Historique.fromJson({
        'passager': [
          {
            'id': 'd1',
            'trajetId': 't1',
            'passagerId': 'moi',
            'passagerNom': '',
            'date': '2026-12-01T09:00:00.000Z',
            'statut': 'REFUSEE',
            'modePaiement': 'CARTE',
            'trajet': trajet('t1'),
          },
        ],
        'conducteur': [
          {
            ...trajet('t2'),
            'passagers': [
              {'id': 'p1', 'nom': 'Youssef Jmail', 'modePaiement': 'ESPECES'},
            ],
          },
        ],
      });
      final (demande, trajetDemande) = h.commePassager.single;
      expect(demande.statut, StatutDemande.refusee);
      expect(demande.modePaiement, ModePaiement.carte);
      expect(trajetDemande.conducteurNom, 'Sami Ben Ali');
      final conduit = h.commeConducteur.single;
      expect(conduit.trajet.id, 't2');
      expect(conduit.passagers.single.nom, 'Youssef Jmail');
      expect(conduit.passagers.single.modePaiement, ModePaiement.especes);
    });
  });

  group('jourEtHeure', () {
    test("« Aujourd'hui », « Hier », « Demain », sinon la date complète", () {
      expect(
        jourEtHeure(DateTime(2026, 12, 8, 7, 5), maintenant: _maintenant),
        "Aujourd'hui · 07:05",
      );
      expect(
        jourEtHeure(DateTime(2026, 12, 7, 18, 0), maintenant: _maintenant),
        'Hier · 18:00',
      );
      expect(
        jourEtHeure(DateTime(2026, 12, 9, 8, 0), maintenant: _maintenant),
        'Demain · 08:00',
      );
      expect(
        jourEtHeure(DateTime(2026, 11, 30, 8, 0), maintenant: _maintenant),
        '30/11/2026 · 08:00',
      );
    });
  });

  group('Page Historique', () {
    testWidgets('onglet Passager : demandes acceptées, refusées et en attente', (
      t,
    ) async {
      await grandEcran(t);
      await t.pumpWidget(_app(() async => _historique));
      await t.pumpAndSettle();

      expect(find.text('Historique'), findsOneWidget);
      // Chaque demande avec son statut, même celle que le conducteur a refusée.
      expect(find.text('ACCEPTÉE'), findsOneWidget);
      expect(find.text('REFUSÉE'), findsOneWidget);
      expect(find.text('EN ATTENTE'), findsOneWidget);
      // Départ, arrivée, date, heure, conducteur, prix et paiement.
      expect(find.text('La Marsa'), findsOneWidget);
      expect(find.text('Lac 2'), findsOneWidget);
      expect(find.text('Demain · 18:00'), findsOneWidget);
      expect(find.text('Inès Trabelsi'), findsOneWidget);
      expect(find.text('3,5 DT / place'), findsOneWidget);
      expect(find.text('Carte bancaire'), findsOneWidget);
      // Rien de l'onglet Conducteur.
      expect(find.text('Ben Arous'), findsNothing);
    });

    testWidgets('onglet Conducteur : trajets, date, heure et passagers', (
      t,
    ) async {
      await grandEcran(t);
      await t.pumpWidget(_app(() async => _historique));
      await t.pumpAndSettle();
      await t.tap(ongletConducteur);
      await t.pumpAndSettle();

      expect(find.text('Ben Arous'), findsOneWidget);
      expect(find.text('12/12/2026 · 07:30'), findsOneWidget);
      expect(find.text('À VENIR'), findsOneWidget);
      expect(find.text('TERMINÉ'), findsOneWidget);
      expect(find.text('Aucun passager'), findsOneWidget);
      expect(find.text('2 passagers'), findsOneWidget);
      expect(find.text('Youssef Jmail'), findsOneWidget);
      expect(find.text('Adem Youssfi'), findsOneWidget);
      // Rien de l'onglet Passager.
      expect(find.text('REFUSÉE'), findsNothing);
    });

    testWidgets('historique vide : un message dans chaque onglet', (t) async {
      await grandEcran(t);
      await t.pumpWidget(_app(() async => const Historique()));
      await t.pumpAndSettle();
      expect(find.text('Aucun trajet comme passager'), findsOneWidget);

      await t.tap(ongletConducteur);
      await t.pumpAndSettle();
      expect(find.text('Aucun trajet comme conducteur'), findsOneWidget);
    });

    testWidgets('erreur du serveur : message, puis « Réessayer » recharge', (
      t,
    ) async {
      await grandEcran(t);
      var appels = 0;
      await t.pumpWidget(
        _app(() async {
          appels++;
          if (appels == 1) throw erreurServeur('unavailable');
          return _historique;
        }),
      );
      await t.pumpAndSettle();
      expect(find.text('Historique indisponible'), findsOneWidget);
      expect(
        find.text(
          'Le serveur ne répond pas. Vérifiez votre connexion et réessayez.',
        ),
        findsOneWidget,
      );

      await t.tap(find.text('Réessayer'));
      await t.pumpAndSettle();
      expect(appels, 2);
      expect(find.text('ACCEPTÉE'), findsOneWidget);
    });

    testWidgets('pendant le chargement, une roue tourne', (t) async {
      await t.pumpWidget(
        _app(
          () => Future.delayed(const Duration(seconds: 1), () => _historique),
        ),
      );
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
