// Responsable : Dev C (Hedi & Youssef)
// Appels serveur des écrans « Demandes », « Mode de paiement » et « Notez votre trajet ».
// Chaque écran reçoit ces fonctions en paramètre : les tests les remplacent par des fausses.
import 'package:cloud_functions/cloud_functions.dart';

import '../../core/i18n/langue.dart';
import '../../core/services/backend.dart';
import '../../models/models.dart';
import 'demande_recue.dart';

typedef ChargeurDemandes = Future<List<DemandeRecue>> Function();
typedef RepondeurDemande = Future<void> Function(
  String demandeId, {
  required bool accepter,
});
typedef EnvoyeurDemande = Future<void> Function(
  String trajetId,
  ModePaiement mode,
);
typedef ChargeurTrajet = Future<Trajet> Function(String trajetId);
typedef EnvoyeurAvis = Future<void> Function(
  String trajetId,
  int note,
  String commentaire,
);

/// Demandes reçues par le conducteur connecté, avec leur trajet.
Future<List<DemandeRecue>> demandesServeur() async => [
  for (final (demande, trajet) in await Backend.instance.demandesRecues())
    DemandeRecue(demande: demande, trajet: trajet),
];

Future<void> reponseServeur(String demandeId, {required bool accepter}) =>
    accepter
    ? Backend.instance.accepterDemande(demandeId)
    : Backend.instance.refuserDemande(demandeId);

Future<void> demandeServeur(String trajetId, ModePaiement mode) =>
    Backend.instance.creerDemande(trajetId, mode);

Future<Trajet> trajetServeur(String trajetId) =>
    Backend.instance.trajetParId(trajetId);

Future<void> avisServeur(String trajetId, int note, String commentaire) =>
    Backend.instance.creerAvis(trajetId, note, commentaire);

/// Message à afficher quand un appel serveur (demande, réponse, avis) échoue.
/// Les messages du serveur (functions/src/demandes.ts, avis.ts) sont traduits ici.
String messageErreurDemandes(Object erreur) {
  if (erreur is FirebaseFunctionsException) {
    switch (erreur.code) {
      case 'unavailable':
      case 'deadline-exceeded':
        return tr(
          'Le serveur ne répond pas. Vérifiez votre connexion et réessayez.',
        );
      case 'unauthenticated':
        return tr('Session expirée. Reconnectez-vous.');
      case 'failed-precondition':
        return switch (erreur.message) {
          'Vous êtes le conducteur de ce trajet.' => tr(
            'Vous ne pouvez pas réserver votre propre trajet.',
          ),
          'Plus de place disponible.' => tr(
            'Plus de place disponible sur ce trajet.',
          ),
          'Demande déjà traitée.' => tr('Cette demande a déjà été traitée.'),
          _ => tr("Ce trajet n'est plus disponible."),
        };
      case 'permission-denied':
        return erreur.message == 'Demande introuvable.'
            ? tr('Demande introuvable.')
            : tr("Vous n'avez pas voyagé sur ce trajet.");
      case 'already-exists':
        return tr('Vous avez déjà noté ce trajet.');
      case 'not-found':
        return tr('Trajet introuvable.');
    }
  }
  return tr('Une erreur est survenue. Réessayez.');
}
