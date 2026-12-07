// Responsable : Dev C (Hedi & Youssef) — réglages gardés sur le téléphone.
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Version de l'application (la même que `version:` dans pubspec.yaml, un test le vérifie).
const versionCargo = '1.0.0';

const _cleNotifications = 'notifications';

/// Notifications activées ? Oui par défaut.
/// TODO(Dev C, #5 / #20): ne pas afficher les notifications FCM si l'utilisateur les a coupées.
Future<bool> lireNotifications() async {
  try {
    return (await SharedPreferences.getInstance()).getBool(_cleNotifications) ??
        true;
  } catch (e) {
    debugPrint('Réglage des notifications illisible : $e');
    return true;
  }
}

Future<void> enregistrerNotifications(bool actives) async {
  try {
    await (await SharedPreferences.getInstance()).setBool(
      _cleNotifications,
      actives,
    );
  } catch (e) {
    debugPrint('Réglage des notifications non enregistré : $e');
  }
}
