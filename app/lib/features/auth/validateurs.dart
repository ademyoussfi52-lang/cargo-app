// Responsable : Dev A (Adem) — règles de validation des formulaires de compte.
import 'auth_service.dart';

class Validateurs {
  static String? telephone(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Entrez votre numéro de téléphone.';
    }
    if (AuthService.normaliserTelephone(v) == null) {
      return 'Numéro tunisien à 8 chiffres (ex. 22 345 678).';
    }
    return null;
  }

  static String? nom(String? v, String champ) {
    if (v == null || v.trim().isEmpty) return 'Entrez votre $champ.';
    if (v.trim().length < 2) return 'Le $champ est trop court.';
    return null;
  }

  static String? nouveauMotDePasse(String? v) {
    if (v == null || v.isEmpty) return 'Choisissez un mot de passe.';
    if (v.length < 6) return '6 caractères minimum.';
    return null;
  }
}
