// Responsable : Dev B (Mouhamed Ali)
// Itinéraire routier réel entre deux lieux (comme dans une appli GPS), via OSRM :
// serveur public gratuit, sans clé, basé sur les routes d'OpenStreetMap.
// Usage raisonnable seulement (démo du projet) : une requête quand départ/arrivée changent.
import 'dart:convert';

import 'package:latlong2/latlong.dart';

import '../../models/lieu.dart';
import 'lire_url_io.dart' if (dart.library.js_interop) 'lire_url_web.dart';

/// Route calculée : tracé sur les routes, distance et durée en voiture.
class Itineraire {
  const Itineraire({
    required this.points,
    required this.distanceMetres,
    required this.dureeSecondes,
  });

  final List<LatLng> points;
  final double distanceMetres;
  final double dureeSecondes;

  /// Ex. « 12,4 km · 18 min ».
  String get resume =>
      '${formaterDistance(distanceMetres)} · ${formaterDuree(dureeSecondes)}';
}

/// Calcule l'itinéraire, ou `null` si aucune route n'est disponible. Injectable pour les tests.
typedef ChargeurItineraire = Future<Itineraire?> Function(
  Lieu depart,
  Lieu arrivee,
);

/// Lit une adresse web et renvoie le texte de la réponse.
typedef LireUrl = Future<String> Function(Uri uri);

const _serveurOsrm = 'router.project-osrm.org';

/// Nombre d'essais quand le serveur OSRM (public, gratuit) ne répond pas : il échoue parfois.
const essaisOsrm = 3;

/// Itinéraire en voiture via OSRM. Ne lève jamais d'erreur : `null` en cas d'échec.
/// Si le réseau ou le serveur échoue, réessaie ([essaisOsrm] fois en tout, pause croissante).
/// Une réponse « pas de route » n'est pas réessayée.
Future<Itineraire?> itineraireOsrm(
  Lieu depart,
  Lieu arrivee, {
  LireUrl? lireUrl,
  Duration pause = const Duration(seconds: 1),
}) async {
  // OSRM attend « longitude,latitude ».
  String coord(Lieu l) => '${l.longitude},${l.latitude}';
  final uri = Uri.https(
    _serveurOsrm,
    '/route/v1/driving/${coord(depart)};${coord(arrivee)}',
    {'overview': 'full', 'geometries': 'geojson'},
  );
  for (var essai = 1; essai <= essaisOsrm; essai++) {
    try {
      return itineraireDepuisOsrm(await (lireUrl ?? lireUrlParDefaut)(uri));
    } catch (_) {
      if (essai < essaisOsrm) await Future<void>.delayed(pause * essai);
    }
  }
  return null;
}

/// Lit la réponse JSON d'OSRM. `null` si pas de route ou réponse inattendue.
Itineraire? itineraireDepuisOsrm(String corps) {
  try {
    final json = jsonDecode(corps) as Map<String, dynamic>;
    final routes = json['routes'] as List?;
    if (json['code'] != 'Ok' || routes == null || routes.isEmpty) return null;
    final route = routes.first as Map<String, dynamic>;
    final coords =
        (route['geometry'] as Map<String, dynamic>)['coordinates'] as List;
    final points = [
      for (final c in coords.cast<List>())
        LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
    ];
    if (points.length < 2) return null;
    return Itineraire(
      points: points,
      distanceMetres: (route['distance'] as num).toDouble(),
      dureeSecondes: (route['duration'] as num).toDouble(),
    );
  } catch (_) {
    return null;
  }
}

/// « 850 m » ou « 12,4 km ».
String formaterDistance(double metres) {
  if (metres < 1000) return '${metres.round()} m';
  return '${(metres / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
}

/// « 18 min » ou « 1 h 05 » (au moins 1 min).
String formaterDuree(double secondes) {
  final minutes = (secondes / 60).round().clamp(1, 1 << 30);
  if (minutes < 60) return '$minutes min';
  return '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')}';
}
