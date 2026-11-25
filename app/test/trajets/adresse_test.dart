import 'package:cargo/features/trajets/adresse.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('adresseDepuisNominatim', () {
    test('lieu nommé : nom + quartier', () {
      const corps = '''
{"name": "SUP'COM", "display_name": "SUP'COM, Cité Technologique, Ariana, Tunisie",
 "address": {"amenity": "SUP'COM", "road": "Rue Raoued", "suburb": "Cité Technologique", "city": "Ariana"}}''';

      expect(adresseDepuisNominatim(corps), "SUP'COM, Cité Technologique");
    });

    test('sans nom : rue (avec numéro) + ville', () {
      const corps = '''
{"name": "", "display_name": "12, Avenue Habib Bourguiba, La Marsa, Tunisie",
 "address": {"house_number": "12", "road": "Avenue Habib Bourguiba", "town": "La Marsa"}}''';

      expect(
        adresseDepuisNominatim(corps),
        '12 Avenue Habib Bourguiba, La Marsa',
      );
    });

    test('ne répète pas deux fois le même mot', () {
      const corps = '''
{"name": "Ariana", "display_name": "Ariana, Tunisie", "address": {"city": "Ariana", "state": "Gouvernorat Ariana"}}''';

      expect(adresseDepuisNominatim(corps), 'Ariana, Gouvernorat Ariana');
    });

    test('rien d\'exploitable dans « address » : début de display_name', () {
      const corps =
          '{"display_name": "Route X, Zone Y, Pays Z", "address": {}}';

      expect(adresseDepuisNominatim(corps), 'Route X, Zone Y');
    });

    test('point sans adresse (mer, erreur) ou réponse illisible → null', () {
      expect(adresseDepuisNominatim('{"error": "Unable to geocode"}'), isNull);
      expect(adresseDepuisNominatim('<html>erreur</html>'), isNull);
    });
  });

  group('adresseNominatim', () {
    test('interroge Nominatim en français, au niveau du bâtiment', () async {
      Uri? demandee;
      final nom = await adresseNominatim(
        const LatLng(36.892, 10.1875),
        lireUrl: (uri) async {
          demandee = uri;
          return '{"name": "SUP\'COM", "address": {"suburb": "Cité Technologique"}}';
        },
      );

      expect(nom, "SUP'COM, Cité Technologique");
      expect(demandee!.host, 'nominatim.openstreetmap.org');
      expect(demandee!.path, '/reverse');
      expect(demandee!.queryParameters, {
        'lat': '36.892',
        'lon': '10.1875',
        'format': 'jsonv2',
        'zoom': '18',
        'accept-language': 'fr',
      });
    });

    test('réseau en panne → null (sans planter)', () async {
      final nom = await adresseNominatim(
        const LatLng(0, 0),
        lireUrl: (_) async => throw Exception('hors ligne'),
      );

      expect(nom, isNull);
    });
  });
}
