// Responsable : Dev B (Mouhamed Ali)
// Nom réel d'un point de la carte (géocodage inverse) via Nominatim, le service d'adresses
// gratuit d'OpenStreetMap. Usage raisonnable (règles Nominatim) : une requête par point touché.
import 'dart:convert';

import 'package:latlong2/latlong.dart';

import 'itineraire.dart' show LireUrl;
import 'lire_url_io.dart' if (dart.library.js_interop) 'lire_url_web.dart';

/// Renvoie un nom lisible pour un point, ou `null` si introuvable. Injectable pour les tests.
typedef ChercheurAdresse = Future<String?> Function(LatLng point);

/// Nom du lieu en français (ex. « Avenue Habib Bourguiba, La Marsa »). Ne lève jamais d'erreur.
Future<String?> adresseNominatim(LatLng point, {LireUrl? lireUrl}) async {
  final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
    'lat': '${point.latitude}',
    'lon': '${point.longitude}',
    'format': 'jsonv2',
    'zoom': '18',
    'accept-language': 'fr',
  });
  try {
    return adresseDepuisNominatim(await (lireUrl ?? lireUrlParDefaut)(uri));
  } catch (_) {
    return null;
  }
}

/// Construit « lieu, quartier/ville » à partir de la réponse de Nominatim.
String? adresseDepuisNominatim(String corps) {
  try {
    final json = jsonDecode(corps) as Map<String, dynamic>;
    if (json.containsKey('error')) return null;
    final a = (json['address'] as Map?)?.cast<String, dynamic>() ?? const {};
    String? champ(String cle) {
      final v = (cle == 'name' ? json[cle] : a[cle])?.toString().trim();
      return v == null || v.isEmpty ? null : v;
    }

    final rue = champ('road');
    final numero = champ('house_number');
    final lieu =
        champ('name') ??
        (rue != null ? [?numero, rue].join(' ') : null) ??
        champ('neighbourhood') ??
        champ('suburb') ??
        champ('village') ??
        champ('town') ??
        champ('city');
    final zone = [
      'suburb',
      'city_district',
      'town',
      'village',
      'city',
      'state',
    ].map(champ).whereType<String>().where((z) => z != lieu).firstOrNull;

    if (lieu != null) return zone == null ? lieu : '$lieu, $zone';

    final morceaux = (json['display_name'] as String? ?? '')
        .split(',')
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty);
    return morceaux.isEmpty ? null : morceaux.take(2).join(', ');
  } catch (_) {
    return null;
  }
}
