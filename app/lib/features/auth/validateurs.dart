// Responsable : Dev A (Adem) — règles de validation des formulaires de compte.
import '../../core/i18n/langue.dart';
import 'auth_service.dart';

class Validateurs {
  static String? telephone(String? v) {
    if (v == null || v.trim().isEmpty) {
      return tr('Entrez votre numéro de téléphone.');
    }
    if (AuthService.normaliserTelephone(v) == null) {
      return tr('Numéro tunisien à 8 chiffres (ex. 22 345 678).');
    }
    return null;
  }

  static String? nom(String? v, String champ) {
    if (v == null || v.trim().isEmpty) {
      return tr('Entrez votre {champ}.', {'champ': tr(champ)});
    }
    if (v.trim().length < 2) {
      return tr('Le {champ} est trop court.', {'champ': tr(champ)});
    }
    return null;
  }

  static String? nouveauMotDePasse(String? v) {
    if (v == null || v.isEmpty) return tr('Choisissez un mot de passe.');
    if (v.length < 6) return tr('6 caractères minimum.');
    return null;
  }
}
