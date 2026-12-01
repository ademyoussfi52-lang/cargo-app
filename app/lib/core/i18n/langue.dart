// FICHIER PARTAGÉ — langue de l'application : Français (par défaut), العربية, English.
//
// Pour traduire un texte : écrire le texte français dans tr('…') et ajouter sa
// traduction anglaise et arabe dans traductions.dart (un test vérifie qu'il n'en
// manque aucune). Valeurs variables : tr('Bienvenue {prenom} !', {'prenom': p}).
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'traductions.dart';

enum Langue {
  francais('fr', 'Français'),
  arabe('ar', 'العربية'),
  anglais('en', 'English');

  const Langue(this.code, this.nom);

  /// Code ISO (fr, ar, en).
  final String code;

  /// Nom de la langue écrit dans cette langue.
  final String nom;

  Locale get locale => Locale(code);
}

/// Langue affichée en ce moment.
final langueApp = ValueNotifier<Langue>(Langue.francais);

const _cleStockage = 'langue';

/// Recharge la langue choisie lors d'une visite précédente.
Future<void> chargerLangue() async {
  try {
    final code = (await SharedPreferences.getInstance()).getString(
      _cleStockage,
    );
    langueApp.value = Langue.values.firstWhere(
      (l) => l.code == code,
      orElse: () => Langue.francais,
    );
  } catch (e) {
    debugPrint('Langue enregistrée illisible : $e');
  }
}

/// Change la langue de toute l'application et la retient pour la prochaine fois.
Future<void> changerLangue(Langue langue) async {
  langueApp.value = langue;
  try {
    await (await SharedPreferences.getInstance()).setString(
      _cleStockage,
      langue.code,
    );
  } catch (e) {
    debugPrint('Langue non enregistrée : $e');
  }
}

/// Traduit [francais] dans la langue choisie (le texte français sert de clé).
/// Les `{nom}` sont remplacés par [valeurs].
String tr(String francais, [Map<String, Object?> valeurs = const {}]) {
  final t = traductions[francais];
  var texte = switch (langueApp.value) {
    Langue.francais => francais,
    Langue.anglais => t?.$1 ?? francais,
    Langue.arabe => t?.$2 ?? francais,
  };
  valeurs.forEach((cle, v) => texte = texte.replaceAll('{$cle}', '$v'));
  return texte;
}
