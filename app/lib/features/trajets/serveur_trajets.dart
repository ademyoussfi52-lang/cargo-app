// Responsable : Dev B (Mouhamed Ali)
// Liens entre l'Accueil, les Offres et le serveur (functions/src/trajets.ts) :
// - le trajet recherché depuis l'Accueil, lu par Offres « Pour mon trajet » ;
// - un compteur augmenté après chaque publication, pour que les Offres se rechargent ;
// - les appels serveur (injectables pour les tests) et les messages d'erreur lisibles.
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../../core/i18n/langue.dart';
import '../../core/services/backend.dart';
import '../../models/models.dart';

/// Trajet recherché. Ni `const` ni égalité par valeur : chaque recherche est un objet
/// nouveau, donc chercher deux fois le même trajet relance quand même la recherche.
class RechercheTrajet {
  RechercheTrajet({required this.depart, required this.arrivee});
  final Lieu depart;
  final Lieu arrivee;
}

/// Dernier trajet recherché depuis l'Accueil (`null` tant qu'on n'a rien cherché).
final rechercheCourante = ValueNotifier<RechercheTrajet?>(null);

/// Augmente après chaque trajet publié : les Offres se rechargent.
final offresModifiees = ValueNotifier<int>(0);

typedef ChargeurOffres = Future<List<Trajet>> Function();
typedef RechercheurOffres = Future<List<Trajet>> Function(
  Lieu depart,
  Lieu arrivee,
);
typedef PublieurTrajet = Future<String> Function({
  required Lieu depart,
  required Lieu arrivee,
  required DateTime dateHeure,
  required int places,
  required double prix,
});

/// Onglet « Toutes » : trajets publiés à venir.
Future<List<Trajet>> offresServeur() => Backend.instance.listerOffres();

/// Onglet « Pour mon trajet » : départ et arrivée à moins de 3 km (requête géo côté serveur).
Future<List<Trajet>> rechercheServeur(Lieu depart, Lieu arrivee) =>
    Backend.instance.rechercherTrajets(depart, arrivee);

/// Publie le trajet ; renvoie son identifiant.
Future<String> publicationServeur({
  required Lieu depart,
  required Lieu arrivee,
  required DateTime dateHeure,
  required int places,
  required double prix,
}) => Backend.instance.publierTrajet(
  depart: depart,
  arrivee: arrivee,
  dateHeure: dateHeure,
  places: places,
  prix: prix,
);

/// Message à afficher quand un appel serveur des trajets échoue.
String messageErreurTrajets(Object erreur) {
  if (erreur is FirebaseFunctionsException) {
    switch (erreur.code) {
      case 'unavailable':
      case 'deadline-exceeded':
        return tr(
          'Le serveur ne répond pas. Vérifiez votre connexion et réessayez.',
        );
      case 'unauthenticated':
        return tr('Session expirée. Reconnectez-vous.');
      case 'failed-precondition' when erreur.message == 'VERIFICATION_REQUISE':
        return tr('Vérifiez votre identité avant de publier un trajet.');
      case 'invalid-argument':
        return tr('Informations du trajet incomplètes.');
    }
  }
  return tr('Une erreur est survenue. Réessayez.');
}
