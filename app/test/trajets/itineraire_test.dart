import 'package:cargo/features/trajets/itineraire.dart';
import 'package:cargo/models/lieu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const _depart = Lieu(
  adresse: 'Ariana Centre',
  latitude: 36.8625,
  longitude: 10.1956,
);
const _arrivee = Lieu(
  adresse: "SUP'COM, Ariana",
  latitude: 36.8920,
  longitude: 10.1875,
);

/// Réponse OSRM minimale (coordonnées GeoJSON : [longitude, latitude]).
const _reponseOk = '''
{
  "code": "Ok",
  "routes": [
    {
      "distance": 12430.5,
      "duration": 1080.2,
      "geometry": {
        "type": "LineString",
        "coordinates": [[10.1956, 36.8625], [10.1901, 36.8750], [10.1875, 36.8920]]
      }
    }
  ]
}
''';

void main() {
  group('itineraireDepuisOsrm', () {
    test('lit les points (lat/lng remis dans le bon ordre), la distance et la durée', () {
      final it = itineraireDepuisOsrm(_reponseOk)!;

      expect(it.points, const [
        LatLng(36.8625, 10.1956),
        LatLng(36.8750, 10.1901),
        LatLng(36.8920, 10.1875),
      ]);
      expect(it.distanceMetres, 12430.5);
      expect(it.dureeSecondes, 1080.2);
    });

    test('renvoie null si OSRM ne trouve pas de route', () {
      expect(itineraireDepuisOsrm('{"code": "NoRoute", "routes": []}'), isNull);
      expect(itineraireDepuisOsrm('{"code": "Ok", "routes": []}'), isNull);
    });

    test('renvoie null si la réponse est illisible', () {
      expect(itineraireDepuisOsrm('<html>erreur</html>'), isNull);
      expect(
        itineraireDepuisOsrm('{"code": "Ok", "routes": [{"distance": 1}]}'),
        isNull,
      );
    });
  });

  group('itineraireOsrm', () {
    test('interroge OSRM en voiture avec « longitude,latitude » et le tracé complet', () async {
      Uri? demandee;
      final it = await itineraireOsrm(
        _depart,
        _arrivee,
        lireUrl: (uri) async {
          demandee = uri;
          return _reponseOk;
        },
      );

      expect(it, isNotNull);
      expect(demandee!.host, 'router.project-osrm.org');
      expect(
        demandee!.path,
        '/route/v1/driving/10.1956,36.8625;10.1875,36.892',
      );
      expect(demandee!.queryParameters, {
        'overview': 'full',
        'geometries': 'geojson',
      });
    });

    test(
      'renvoie null (sans planter) si le réseau échoue à chaque essai',
      () async {
        var appels = 0;
        final it = await itineraireOsrm(
          _depart,
          _arrivee,
          pause: Duration.zero,
          lireUrl: (_) async {
            appels++;
            throw Exception('hors ligne');
          },
        );

        expect(it, isNull);
        expect(appels, essaisOsrm);
      },
    );

    test(
      'réessaie quand le serveur échoue une fois, puis trace la route',
      () async {
        var appels = 0;
        final it = await itineraireOsrm(
          _depart,
          _arrivee,
          pause: Duration.zero,
          lireUrl: (_) async {
            appels++;
            if (appels == 1) throw Exception('HTTP 504');
            return _reponseOk;
          },
        );

        expect(it, isNotNull);
        expect(appels, 2);
      },
    );

    test(
      "ne réessaie pas quand OSRM répond qu'il n'y a pas de route",
      () async {
        var appels = 0;
        final it = await itineraireOsrm(
          _depart,
          _arrivee,
          pause: Duration.zero,
          lireUrl: (_) async {
            appels++;
            return '{"code":"NoRoute","routes":[]}';
          },
        );

        expect(it, isNull);
        expect(appels, 1);
      },
    );
  });

  group('résumé lisible', () {
    test('distance en mètres puis en km avec virgule', () {
      expect(formaterDistance(850), '850 m');
      expect(formaterDistance(12430.5), '12,4 km');
      expect(formaterDistance(1000), '1,0 km');
    });

    test('durée en minutes puis en heures', () {
      expect(formaterDuree(1080.2), '18 min');
      expect(formaterDuree(20), '1 min');
      expect(formaterDuree(3900), '1 h 05');
    });

    test('Itineraire.resume combine distance et durée', () {
      final it = itineraireDepuisOsrm(_reponseOk)!;

      expect(it.resume, '12,4 km · 18 min');
    });
  });
}
