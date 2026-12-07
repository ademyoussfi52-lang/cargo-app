// Responsable : Dev B (Mouhamed Ali)
// Position GPS de l'utilisateur (paquet geolocator), pour l'Accueil et la Carte :
// - point bleu « vous êtes ici » et carte centrée dessus ;
// - « Ma position » comme point de départ.
// La permission n'est demandée que lorsque l'appli est ouverte (« pendant l'utilisation »).
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';

/// Raison pour laquelle la position n'a pas pu être obtenue.
enum ProblemePosition {
  /// GPS / localisation désactivé sur le téléphone.
  serviceDesactive,

  /// Permission refusée (elle pourra être redemandée).
  refusee,

  /// Permission refusée « définitivement » : seuls les réglages peuvent la rendre.
  refuseeDefinitivement,

  /// Pas de signal, délai dépassé, appareil sans GPS…
  introuvable,
}

class PositionIndisponible implements Exception {
  const PositionIndisponible(this.probleme);
  final ProblemePosition probleme;

  @override
  String toString() => 'PositionIndisponible($probleme)';
}

/// Renvoie la position actuelle, ou lève [PositionIndisponible]. Injectable pour les tests.
typedef Localisateur = Future<LatLng> Function();

/// Délai maximum pour obtenir un point GPS.
const delaiPosition = Duration(seconds: 10);

/// Position réelle via geolocator (demande la permission si besoin).
Future<LatLng> positionGps() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const PositionIndisponible(ProblemePosition.serviceDesactive);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const PositionIndisponible(ProblemePosition.refuseeDefinitivement);
    }
    if (permission == LocationPermission.denied) {
      throw const PositionIndisponible(ProblemePosition.refusee);
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: delaiPosition,
        ),
      );
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      // Pas de point frais (intérieur, délai dépassé) : la dernière position connue suffit.
      final p = await Geolocator.getLastKnownPosition();
      if (p == null) rethrow;
      return LatLng(p.latitude, p.longitude);
    }
  } on PositionIndisponible {
    rethrow;
  } catch (_) {
    throw const PositionIndisponible(ProblemePosition.introuvable);
  }
}

/// Message à afficher pour [probleme].
String messagePosition(ProblemePosition probleme) => switch (probleme) {
  ProblemePosition.serviceDesactive => tr(
    'Activez la localisation de votre téléphone pour utiliser votre position.',
  ),
  ProblemePosition.refusee => tr(
    "CarGo n'a pas accès à votre position. Autorisez-la pour l'utiliser comme départ.",
  ),
  ProblemePosition.refuseeDefinitivement => tr(
    "L'accès à votre position est bloqué. Autorisez-le dans les réglages de l'appli.",
  ),
  ProblemePosition.introuvable => tr(
    'Position introuvable pour le moment. Réessayez dans un instant.',
  ),
};

/// Affiche le message du problème, avec un bouton vers les réglages quand c'est utile.
void signalerProblemePosition(BuildContext context, ProblemePosition probleme) {
  final reglages = switch (probleme) {
    ProblemePosition.serviceDesactive => Geolocator.openLocationSettings,
    ProblemePosition.refuseeDefinitivement => Geolocator.openAppSettings,
    _ => null,
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(messagePosition(probleme)),
        action: reglages == null
            ? null
            : SnackBarAction(
                label: tr('Réglages'),
                textColor: CargoColors.go,
                onPressed: () => reglages(),
              ),
      ),
    );
}

/// Point bleu « vous êtes ici » (halo + point cerclé de blanc), comme dans une appli GPS.
class PointMaPosition extends StatelessWidget {
  const PointMaPosition({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: CargoColors.blue.withValues(alpha: 0.22),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: CargoColors.blue,
          border: Border.all(color: CargoColors.text, width: 2.5),
        ),
      ),
    );
  }
}
