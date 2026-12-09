// Responsable : Dev A (Adem)
// Connexion par NUMÉRO DE TÉLÉPHONE ou E-MAIL + mot de passe ; mot de passe oublié par e-mail.
// Le compte Firebase Auth porte la vraie adresse e-mail (Firebase envoie lui-même, gratuitement,
// le lien « nouveau mot de passe »). Le numéro est retrouvé côté serveur (fonctions de users.ts) :
// l'app ne voit jamais l'e-mail complet d'un autre compte.
// (Anciens comptes : identifiant interne 216XXXXXXXX@cargo.tn, toujours accepté par le serveur.)
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/i18n/langue.dart';
import '../../core/services/backend.dart';

/// Erreur affichable telle quelle à l'utilisateur.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthService {
  /// Public pour pouvoir créer un faux service dans les tests (`class Faux extends AuthService`).
  AuthService();
  static final AuthService instance = AuthService();

  /// Garde les 8 chiffres d'un numéro tunisien (accepte « +216 22 345 678 », « 22345678 »…).
  /// Retourne `null` si le numéro n'est pas valide.
  static String? normaliserTelephone(String saisie) {
    var chiffres = saisie.replaceAll(RegExp(r'\D'), '');
    if (chiffres.startsWith('00216')) chiffres = chiffres.substring(5);
    if (chiffres.length == 11 && chiffres.startsWith('216')) {
      chiffres = chiffres.substring(3);
    }
    if (!RegExp(r'^[2-9]\d{7}$').hasMatch(chiffres)) return null;
    return chiffres;
  }

  /// « 22345678 » → « +216 22 345 678 »
  static String formaterTelephone(String huitChiffres) =>
      '+216 ${huitChiffres.substring(0, 2)} ${huitChiffres.substring(2, 5)} ${huitChiffres.substring(5)}';

  /// Vrai si la saisie ressemble à une adresse e-mail (nom@domaine.ext).
  static bool estEmail(String saisie) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(saisie.trim());

  /// Codes renvoyés par les fonctions serveur (users.ts) → messages traduits.
  static String messageServeur(String code) => switch (code) {
    'TELEPHONE_DEJA_UTILISE' => tr('Un compte existe déjà avec ce numéro.'),
    'EMAIL_DEJA_UTILISE' => tr('Un compte existe déjà avec cet e-mail.'),
    'EMAIL_INVALIDE' => tr('Adresse e-mail invalide.'),
    'MOT_DE_PASSE_FAIBLE' => tr(
      'Mot de passe trop faible (6 caractères minimum).',
    ),
    'IDENTIFIANTS_INCORRECTS' => tr(
      'Numéro, e-mail ou mot de passe incorrect.',
    ),
    'COMPTE_INTROUVABLE' => tr('Aucun compte avec ce numéro ou cet e-mail.'),
    'AUCUN_EMAIL' => tr("Aucun e-mail n'est lié à ce compte."),
    'TELEPHONE_INVALIDE' => tr('Numéro de téléphone invalide.'),
    'TROP_DE_TENTATIVES' => tr(
      'Trop de tentatives. Réessayez dans quelques minutes.',
    ),
    'ENVOI_IMPOSSIBLE' => tr('Une erreur est survenue. Réessayez.'),
    'MOT_DE_PASSE_INCORRECT' => tr('Mot de passe incorrect.'),
    _ => tr('Une erreur est survenue ({code}).', {'code': code}),
  };

  static AuthException _depuisServeur(FirebaseFunctionsException e) {
    if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
      return AuthException(tr('Pas de connexion internet.'));
    }
    return AuthException(messageServeur(e.message ?? e.code));
  }

  /// Traduit les codes d'erreur Firebase Auth en messages clairs.
  static String messageErreur(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-email' => tr('Numéro, e-mail ou mot de passe incorrect.'),
    'email-already-in-use' => tr('Un compte existe déjà avec cet e-mail.'),
    'weak-password' => tr('Mot de passe trop faible (6 caractères minimum).'),
    'too-many-requests' => tr(
      'Trop de tentatives. Réessayez dans quelques minutes.',
    ),
    'network-request-failed' => tr('Pas de connexion internet.'),
    'user-disabled' => tr('Ce compte a été désactivé.'),
    _ => tr('Une erreur est survenue ({code}).', {'code': code}),
  };

  static const delaiMax = Duration(seconds: 20);
  static AuthException get _horsDelai => AuthException(
    tr('Le serveur ne répond pas. Vérifiez votre connexion et réessayez.'),
  );

  /// Évite qu'un appel réseau bloque l'écran indéfiniment.
  static Future<T> _avecDelai<T>(Future<T> f) =>
      f.timeout(delaiMax, onTimeout: () => throw _horsDelai);

  FirebaseAuth get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      throw AuthException(
        tr('Serveur indisponible : Firebase n\'est pas configuré.'),
      );
    }
  }

  User? get utilisateurActuel {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Ferme une session restée ouverte avant d'appeler le serveur sans compte :
  /// si son compte n'existe plus (ex. émulateurs redémarrés), Firebase n'arrive pas
  /// à rafraîchir le jeton et tous les appels au serveur échouent.
  Future<void> _fermerAncienneSession() async {
    if (utilisateurActuel != null) await _auth.signOut();
  }

  /// [identifiant] : numéro tunisien ou adresse e-mail.
  Future<void> connecter({
    required String identifiant,
    required String motDePasse,
  }) async {
    try {
      await _fermerAncienneSession();
      if (estEmail(identifiant)) {
        await _avecDelai(
          _auth.signInWithEmailAndPassword(
            email: identifiant.trim().toLowerCase(),
            password: motDePasse,
          ),
        );
        return;
      }
      final tel = normaliserTelephone(identifiant);
      if (tel == null) {
        throw AuthException(tr('Numéro de téléphone invalide.'));
      }
      // Le serveur retrouve le compte de ce numéro et vérifie le mot de passe.
      final jeton = await _avecDelai(
        Backend.instance.connexionTelephone(
          telephone: tel,
          motDePasse: motDePasse,
        ),
      );
      await _avecDelai(_auth.signInWithCustomToken(jeton));
    } on FirebaseAuthException catch (e) {
      throw AuthException(messageErreur(e.code));
    } on FirebaseFunctionsException catch (e) {
      throw _depuisServeur(e);
    }
  }

  /// Le serveur crée le compte (e-mail + mot de passe) et le profil, puis on se connecte.
  Future<void> inscrire({
    required String prenom,
    required String nom,
    required String telephone,
    required String email,
    required String motDePasse,
  }) async {
    final tel = normaliserTelephone(telephone);
    if (tel == null) throw AuthException(tr('Numéro de téléphone invalide.'));
    final mail = email.trim().toLowerCase();
    try {
      await _fermerAncienneSession();
      await _avecDelai(
        Backend.instance.inscription(
          prenom: prenom,
          nom: nom,
          telephone: tel,
          email: mail,
          motDePasse: motDePasse,
        ),
      );
      await _avecDelai(
        _auth.signInWithEmailAndPassword(email: mail, password: motDePasse),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(messageErreur(e.code));
    } on FirebaseFunctionsException catch (e) {
      throw _depuisServeur(e);
    }
  }

  /// Envoie le lien « nouveau mot de passe » à l'e-mail du compte.
  /// Retourne l'adresse masquée (ex. « a•••@gmail.com ») à afficher.
  Future<String> demanderNouveauMotDePasse(String identifiant) async {
    final saisie = estEmail(identifiant)
        ? identifiant.trim().toLowerCase()
        : normaliserTelephone(identifiant);
    if (saisie == null) {
      throw AuthException(tr('Numéro à 8 chiffres ou adresse e-mail valide.'));
    }
    try {
      await _fermerAncienneSession();
      return await _avecDelai(
        Backend.instance.demanderNouveauMotDePasse(saisie),
      );
    } on FirebaseFunctionsException catch (e) {
      throw _depuisServeur(e);
    }
  }

  Future<void> deconnecter() => _auth.signOut();

  /// Supprime le compte connecté et toutes ses données (le mot de passe est redemandé),
  /// puis ferme la session.
  Future<void> supprimerCompte(String motDePasse) async {
    try {
      await _avecDelai(Backend.instance.supprimerCompte(motDePasse));
    } on FirebaseFunctionsException catch (e) {
      throw _depuisServeur(e);
    }
    await _auth.signOut();
  }
}
