// Responsable : Dev A (Adem)
// Envoi des photos CIN + permis : Firebase Storage (dossier privé documents/<uid>/),
// puis la fonction serveur `soumettreDocuments` marque le compte comme vérifié.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../core/i18n/langue.dart';
import '../../core/services/backend.dart';

enum PieceDoc {
  cinRecto,
  cinVerso,
  permisRecto,
  permisVerso;

  /// Nom attendu par la fonction serveur `soumettreDocuments`.
  String get cle => name;

  /// Chemin privé (voir storage.rules : seul le propriétaire y a accès).
  String cheminStorage(String uid) => 'documents/$uid/$cle.jpg';
}

/// Erreur affichable telle quelle.
class VerificationException implements Exception {
  const VerificationException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract class VerificationService {
  Future<void> envoyer(Map<PieceDoc, Uint8List> photos);
}

class VerificationServiceFirebase implements VerificationService {
  static const _delai = Duration(seconds: 60);

  @override
  Future<void> envoyer(Map<PieceDoc, Uint8List> photos) async {
    if (photos.length != PieceDoc.values.length) {
      throw VerificationException(tr('Ajoutez les 4 photos (recto et verso).'));
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw VerificationException(
        tr('Connectez-vous pour envoyer vos documents.'),
      );
    }
    try {
      final storage = FirebaseStorage.instance;
      final chemins = <String, String>{};
      await Future.wait(
        photos.entries.map((e) async {
          final chemin = e.key.cheminStorage(uid);
          await storage
              .ref(chemin)
              .putData(e.value, SettableMetadata(contentType: 'image/jpeg'))
              .timeout(_delai);
          chemins[e.key.cle] = chemin;
        }),
      );
      await Backend.instance.soumettreDocuments(chemins).timeout(_delai);
    } catch (e, pile) {
      debugPrint('Envoi des documents impossible : $e\n$pile');
      throw VerificationException(
        tr('Envoi impossible. Vérifiez votre connexion et réessayez.'),
      );
    }
  }
}
