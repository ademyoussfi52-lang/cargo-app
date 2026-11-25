// Responsable : Dev B (Mouhamed Ali)
// Recherche d'un lieu par son nom, pendant la frappe dans les champs Départ / Arrivée.
// - Lieux proposés (démo) filtrés tout de suite, sans réseau.
// - Lieux réels via Photon : service de recherche d'OpenStreetMap prévu pour la saisie au fil
//   de la frappe (Nominatim l'interdit). Gratuit, sans clé ; une requête après une courte pause.
import 'dart:convert';

import '../../models/lieu.dart';
import 'itineraire.dart' show LireUrl;
import 'lire_url_io.dart' if (dart.library.js_interop) 'lire_url_web.dart';

/// Lieux correspondant au texte saisi. Injectable pour les tests.
typedef ChercheurLieux = Future<List<Lieu>> Function(String texte);

/// Lieux proposés quand le champ est vide (étape 1).
const lieuxDemo = [
  Lieu(adresse: "SUP'COM, Ariana", latitude: 36.8920, longitude: 10.1875),
  Lieu(adresse: 'Ariana Centre', latitude: 36.8625, longitude: 10.1956),
  Lieu(
    adresse: 'Tunis, Place Barcelone',
    latitude: 36.7955,
    longitude: 10.1806,
  ),
  Lieu(adresse: 'Les Berges du Lac 2', latitude: 36.8441, longitude: 10.2752),
  Lieu(adresse: 'La Marsa', latitude: 36.8782, longitude: 10.3247),
  Lieu(adresse: 'El Manar', latitude: 36.8380, longitude: 10.1520),
];

/// Nombre minimal de lettres avant d'interroger le serveur.
const longueurMinRecherche = 3;

/// Lieux de démo dont les mots commencent par ceux du texte (sans majuscules, accents ni apostrophes).
/// Ex. « lac » trouve « Les Berges du Lac 2 » mais pas « Place Barcelone ».
List<Lieu> lieuxDemoCorrespondants(String texte) {
  final cherches = normaliser(texte).split(' ').where((m) => m.isNotEmpty);
  bool correspond(Lieu l) {
    final mots = normaliser(l.adresse).split(' ');
    return cherches.every((c) => mots.any((m) => m.startsWith(c)));
  }

  return lieuxDemo.where(correspond).toList();
}

const _accents = {
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'á': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'î': 'i',
  'ï': 'i', //
  'í': 'i',
  'ô': 'o',
  'ö': 'o',
  'ó': 'o',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ú': 'u',
  'ç': 'c',
  'ÿ': 'y',
};

/// « SUP'COM, Ariana » → « supcom ariana ».
String normaliser(String texte) {
  final minuscules = texte
      .toLowerCase()
      .split('')
      .map((c) => _accents[c] ?? c)
      .join();
  return minuscules
      .replaceAll(RegExp(r"['’`]"), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
}

// Tunisie (ouest, sud, est, nord) et centre de Tunis pour classer les résultats proches en premier.
const _cadreTunisie = '7.5,30.2,11.6,37.6';
const _latTunis = '36.84', _lonTunis = '10.20';

/// Lieux réels (Photon / OpenStreetMap). Ne lève jamais d'erreur : liste vide en cas d'échec.
Future<List<Lieu>> lieuxPhoton(String texte, {LireUrl? lireUrl}) async {
  final q = texte.trim();
  if (q.length < longueurMinRecherche) return const [];
  final uri = Uri.https('photon.komoot.io', '/api/', {
    'q': q,
    'lang': 'fr',
    'limit': '6',
    'lat': _latTunis,
    'lon': _lonTunis,
    'bbox': _cadreTunisie,
  });
  try {
    return lieuxDepuisPhoton(await (lireUrl ?? lireUrlParDefaut)(uri));
  } catch (_) {
    return const [];
  }
}

/// Lit la réponse Photon : « nom (ou numéro + rue), quartier/ville », sans doublons.
List<Lieu> lieuxDepuisPhoton(String corps) {
  try {
    final features =
        (jsonDecode(corps) as Map<String, dynamic>)['features'] as List;
    final vus = <String>{};
    final lieux = <Lieu>[];
    for (final f in features.cast<Map<String, dynamic>>()) {
      final p = (f['properties'] as Map?)?.cast<String, dynamic>() ?? const {};
      final coord = ((f['geometry'] as Map?)?['coordinates'] as List?)
          ?.cast<num>();
      String? champ(String cle) {
        final v = p[cle]?.toString().trim();
        return v == null || v.isEmpty ? null : v;
      }

      final rue = champ('street');
      final nom =
          champ('name') ??
          (rue != null ? [?champ('housenumber'), rue].join(' ') : null);
      if (nom == null || coord == null || coord.length < 2) continue;
      final zone = [
        'district',
        'city',
        'county',
        'state',
      ].map(champ).whereType<String>().where((z) => z != nom).firstOrNull;
      final adresse = zone == null ? nom : '$nom, $zone';
      if (!vus.add(adresse)) continue;
      // GeoJSON : [longitude, latitude].
      lieux.add(
        Lieu(
          adresse: adresse,
          latitude: coord[1].toDouble(),
          longitude: coord[0].toDouble(),
        ),
      );
    }
    return lieux;
  } catch (_) {
    return const [];
  }
}
