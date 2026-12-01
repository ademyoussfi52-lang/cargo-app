// Responsable : Dev A (Adem)
// Connexion / inscription par NUMÉRO DE TÉLÉPHONE + MOT DE PASSE.
// Firebase Auth ne gère pas « téléphone + mot de passe » : on convertit le numéro
// en identifiant interne 216XXXXXXXX@cargo.tn (jamais affiché à l'utilisateur).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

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

  static const domaineInterne = 'cargo.tn';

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

  static String identifiant(String huitChiffres) =>
      '216$huitChiffres@$domaineInterne';

  /// Traduit les codes d'erreur Firebase Auth en messages clairs.
  static String messageErreur(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-email' => tr('Numéro ou mot de passe incorrect.'),
    'email-already-in-use' => tr('Un compte existe déjà avec ce numéro.'),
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

  Future<void> connecter({
    required String telephone,
    required String motDePasse,
  }) async {
    final tel = normaliserTelephone(telephone);
    if (tel == null) throw AuthException(tr('Numéro de téléphone invalide.'));
    try {
      await _avecDelai(
        _auth.signInWithEmailAndPassword(
          email: identifiant(tel),
          password: motDePasse,
        ),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(messageErreur(e.code));
    }
  }

  /// Crée le compte Firebase puis le profil MongoDB (via la fonction `creerProfil`).
  /// Si le compte existe déjà avec ce mot de passe (profil non créé la 1re fois), on reprend.
  Future<void> inscrire({
    required String prenom,
    required String nom,
    required String telephone,
    required String motDePasse,
  }) async {
    final tel = normaliserTelephone(telephone);
    if (tel == null) throw AuthException(tr('Numéro de téléphone invalide.'));
    try {
      final cred = await _avecDelai(
        _auth.createUserWithEmailAndPassword(
          email: identifiant(tel),
          password: motDePasse,
        ),
      );
      await cred.user?.updateDisplayName('$prenom $nom');
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use') {
        throw AuthException(messageErreur(e.code));
      }
      await connecter(
        telephone: tel,
        motDePasse: motDePasse,
      ); // reprise d'une inscription interrompue
    }
    try {
      await _avecDelai(
        Backend.instance.creerProfil(
          nom: nom,
          prenom: prenom,
          telephone: formaterTelephone(tel),
        ),
      );
    } catch (e, pile) {
      debugPrint('creerProfil a échoué : $e\n$pile');
      throw AuthException(
        tr(
          'Compte créé, mais le profil n\'a pas pu être enregistré. Réessayez.',
        ),
      );
    }
  }

  Future<void> deconnecter() => _auth.signOut();
}
