import 'package:cargo/features/trajets/serveur_trajets.dart';
import 'package:cargo/models/models.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

const _tunis = Lieu(adresse: 'Tunis centre', latitude: 36.8, longitude: 10.18);
const _supcom = Lieu(
  adresse: "SUP'COM, Ariana",
  latitude: 36.8919,
  longitude: 10.1878,
);

void main() {
  final maintenant = DateTime(2026, 12, 7, 17, 30);

  /// Règle enfreinte par une publication valide, modifiée par les paramètres donnés.
  String? regle({
    Lieu depart = _tunis,
    Lieu arrivee = _supcom,
    DateTime? dateHeure,
    int places = 3,
    double prix = 5,
  }) => reglePublicationEnfreinte(
    depart: depart,
    arrivee: arrivee,
    dateHeure: dateHeure ?? maintenant.add(const Duration(hours: 1)),
    places: places,
    prix: prix,
    maintenant: maintenant,
  );

  group('reglePublicationEnfreinte (mêmes règles que le serveur)', () {
    test('une publication normale passe', () {
      expect(regle(), isNull);
      expect(regle(prix: 0), isNull, reason: 'trajet gratuit permis');
      expect(regle(places: 8, prix: 200), isNull);
      expect(
        regle(dateHeure: maintenant.add(const Duration(days: 60))),
        isNull,
      );
    });

    test('heure déjà passée', () {
      expect(
        regle(dateHeure: maintenant.subtract(const Duration(minutes: 1))),
        'DATE_PASSEE',
      );
    });

    test('départ trop lointain (plus de 60 jours)', () {
      expect(
        regle(dateHeure: maintenant.add(const Duration(days: 70))),
        'DATE_TROP_LOINTAINE',
      );
    });

    test('places entre 1 et 8', () {
      expect(regle(places: 0), 'PLACES_INVALIDES');
      expect(regle(places: 9), 'PLACES_INVALIDES');
    });

    test('prix entre 0 et 200 DT', () {
      expect(regle(prix: -1), 'PRIX_INVALIDE');
      expect(regle(prix: 200.5), 'PRIX_INVALIDE');
      expect(regle(prix: double.nan), 'PRIX_INVALIDE');
    });

    test('départ et arrivée à moins de 500 m', () {
      const voisin = Lieu(
        adresse: 'Tunis centre, rue voisine',
        latitude: 36.801,
        longitude: 10.181,
      );
      expect(regle(arrivee: voisin), 'LIEUX_TROP_PROCHES');
    });
  });

  group('messages', () {
    test('chaque code du serveur a un message', () {
      for (final code in [
        'DATE_PASSEE',
        'DATE_TROP_LOINTAINE',
        'DATE_INVALIDE',
        'PLACES_INVALIDES',
        'PRIX_INVALIDE',
        'LIEU_INVALIDE',
        'LIEUX_TROP_PROCHES',
      ]) {
        expect(messageRegle(code), isNotNull, reason: code);
      }
      expect(messageRegle('INCONNU'), isNull);
    });

    test(
      'une erreur « invalid-argument » du serveur donne le message précis',
      () {
        expect(
          messageErreurTrajets(
            FirebaseFunctionsException(
              code: 'invalid-argument',
              message: 'DATE_PASSEE',
            ),
          ),
          "L'heure de départ est déjà passée. Choisissez une heure à venir.",
        );
        expect(
          messageErreurTrajets(
            FirebaseFunctionsException(code: 'invalid-argument', message: '?'),
          ),
          'Informations du trajet incomplètes.',
        );
      },
    );
  });

  group('offresVisibles', () {
    Trajet offre(String id, DateTime date, {double note = 4, int places = 2}) =>
        Trajet(
          id: id,
          conducteurId: 'c-$id',
          conducteurNom: id,
          conducteurNote: note,
          conducteurNbAvis: 3,
          depart: _tunis,
          arrivee: _supcom,
          dateHeure: date,
          placesLibres: places,
          prixParPlace: 3,
          statut: StatutTrajet.publie,
        );

    List<String> ids(List<Trajet> t) => [for (final o in t) o.id];

    test('trie par jour, puis par note, puis par heure', () {
      final offres = [
        offre('demain-5', DateTime(2026, 12, 8, 8), note: 5),
        offre('auj-3-tot', DateTime(2026, 12, 7, 18), note: 3),
        offre('auj-5', DateTime(2026, 12, 7, 21), note: 5),
        offre('auj-3-tard', DateTime(2026, 12, 7, 20), note: 3),
        offre('demain-2', DateTime(2026, 12, 8, 7), note: 2),
      ];
      expect(ids(offresVisibles(offres, maintenant: maintenant)), [
        'auj-5',
        'auj-3-tot',
        'auj-3-tard',
        'demain-5',
        'demain-2',
      ]);
    });

    test('masque les trajets déjà partis et les trajets complets', () {
      final offres = [
        offre('parti', DateTime(2026, 12, 7, 17), note: 5),
        offre('maintenant', maintenant),
        offre('complet', DateTime(2026, 12, 7, 19), places: 0),
        offre('ok', DateTime(2026, 12, 7, 19)),
      ];
      expect(ids(offresVisibles(offres, maintenant: maintenant)), ['ok']);
    });
  });
}
