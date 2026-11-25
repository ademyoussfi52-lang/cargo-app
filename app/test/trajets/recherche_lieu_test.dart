import 'package:cargo/features/trajets/recherche_lieu.dart';
import 'package:flutter_test/flutter_test.dart';

/// Réponse Photon (OpenStreetMap) réduite, comme pour « berges du lac ».
const reponsePhoton = '''
{"type":"FeatureCollection","features":[
 {"type":"Feature","properties":{"name":"Les Berges du Lac II","district":"Taieb Mhiri","city":"Tunis","country":"Tunisie"},
  "geometry":{"type":"Point","coordinates":[10.2708553,36.8455252]}},
 {"type":"Feature","properties":{"street":"Rue de Marseille","housenumber":"12","city":"Tunis"},
  "geometry":{"type":"Point","coordinates":[10.18,36.80]}},
 {"type":"Feature","properties":{"name":"Les Berges du Lac II","district":"Taieb Mhiri","city":"Tunis"},
  "geometry":{"type":"Point","coordinates":[10.2709,36.8456]}},
 {"type":"Feature","properties":{"name":"Tunis","city":"Tunis","state":"Gouvernorat Tunis"},
  "geometry":{"type":"Point","coordinates":[10.18,36.80]}},
 {"type":"Feature","properties":{},"geometry":{"type":"Point","coordinates":[10,36]}}
]}
''';

void main() {
  group('lieuxDepuisPhoton', () {
    test('Nom + quartier, coordonnées dans le bon ordre (lat, lon)', () {
      final lieux = lieuxDepuisPhoton(reponsePhoton);

      expect(lieux.first.adresse, 'Les Berges du Lac II, Taieb Mhiri');
      expect(lieux.first.latitude, closeTo(36.8455, 1e-4));
      expect(lieux.first.longitude, closeTo(10.2709, 1e-4));
    });

    test('Rue avec numéro quand il n’y a pas de nom', () {
      expect(
        lieuxDepuisPhoton(reponsePhoton)[1].adresse,
        '12 Rue de Marseille, Tunis',
      );
    });

    test('Zone différente du nom, doublons et lieux sans nom ignorés', () {
      final adresses = lieuxDepuisPhoton(reponsePhoton)
          .map((l) => l.adresse)
          .toList();

      expect(adresses, [
        'Les Berges du Lac II, Taieb Mhiri',
        '12 Rue de Marseille, Tunis',
        'Tunis, Gouvernorat Tunis',
      ]);
    });

    test('Réponse illisible : liste vide', () {
      expect(lieuxDepuisPhoton('pas du json'), isEmpty);
      expect(lieuxDepuisPhoton('{"features":"?"}'), isEmpty);
    });
  });

  group('lieuxPhoton', () {
    test(
      'Demande en français, autour de Tunis, limitée à la Tunisie',
      () async {
        Uri? demandee;
        final lieux = await lieuxPhoton(
          'berges du lac',
          lireUrl: (uri) async {
            demandee = uri;
            return reponsePhoton;
          },
        );

        expect(lieux, hasLength(3));
        expect(demandee!.host, 'photon.komoot.io');
        expect(demandee!.queryParameters['q'], 'berges du lac');
        expect(demandee!.queryParameters['lang'], 'fr');
        expect(demandee!.queryParameters['bbox'], isNotEmpty);
      },
    );

    test('Texte trop court : aucune requête', () async {
      var appels = 0;
      final lieux = await lieuxPhoton(
        ' la ',
        lireUrl: (_) async {
          appels++;
          return reponsePhoton;
        },
      );

      expect(lieux, isEmpty);
      expect(appels, 0);
    });

    test('Erreur réseau : liste vide, sans exception', () async {
      final lieux = await lieuxPhoton(
        'marsa',
        lireUrl: (_) => Future.error(Exception('hors ligne')),
      );

      expect(lieux, isEmpty);
    });
  });

  group('lieuxDemoCorrespondants', () {
    test('Texte vide : tous les lieux proposés', () {
      expect(lieuxDemoCorrespondants(''), hasLength(lieuxDemo.length));
    });

    test('Filtre sans tenir compte des majuscules, accents et apostrophes', () {
      expect(lieuxDemoCorrespondants('LAC').map((l) => l.adresse), [
        'Les Berges du Lac 2',
      ]);
      expect(lieuxDemoCorrespondants('supcom').map((l) => l.adresse), [
        "SUP'COM, Ariana",
      ]);
      expect(lieuxDemoCorrespondants('él mànar').map((l) => l.adresse), [
        'El Manar',
      ]);
    });

    test('Aucun lieu correspondant', () {
      expect(lieuxDemoCorrespondants('Sfax'), isEmpty);
    });
  });
}
