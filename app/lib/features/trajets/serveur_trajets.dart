// Responsable : Dev B (Mouhamed Ali)
// Liens entre l'Accueil, les Offres et le serveur (functions/src/trajets.ts) :
// - le trajet recherché depuis l'Accueil, lu par Offres « Pour mon trajet » ;
// - un compteur augmenté après chaque publication, pour que les Offres se rechargent ;
// - les appels serveur (injectables pour les tests) et les messages d'erreur lisibles ;
// - les règles d'une publication, vérifiées ici avant l'envoi ET par le serveur.
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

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

/// Offres à montrer aux passagers : seulement les trajets à venir avec au
/// moins une place libre, triés par jour (le plus proche d'abord), puis par
/// note du conducteur (la meilleure d'abord), puis par heure.
List<Trajet> offresVisibles(List<Trajet> offres, {DateTime? maintenant}) {
  final now = maintenant ?? DateTime.now();
  final visibles = offres
      .where((t) => t.dateHeure.isAfter(now) && t.placesLibres > 0)
      .toList();
  int jour(DateTime d) {
    final l = d.toLocal();
    return l.year * 10000 + l.month * 100 + l.day;
  }

  visibles.sort((a, b) {
    final parJour = jour(a.dateHeure).compareTo(jour(b.dateHeure));
    if (parJour != 0) return parJour;
    final parNote = b.conducteurNote.compareTo(a.conducteurNote);
    if (parNote != 0) return parNote;
    return a.dateHeure.compareTo(b.dateHeure);
  });
  return visibles;
}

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

// Règles d'une publication : les mêmes que functions/src/trajets.ts.
const placesMax = 8;
const prixMax = 200.0; // DT par place
const joursMax = 60; // le calendrier ne propose pas plus loin
const distanceMinMetres = 500; // départ et arrivée distincts

/// Codes des règles d'une publication : ceux que renvoie le serveur (message d'erreur).
abstract final class CodeRegle {
  static const lieuInvalide = 'LIEU_INVALIDE';
  static const lieuxTropProches = 'LIEUX_TROP_PROCHES';
  static const dateInvalide = 'DATE_INVALIDE';
  static const datePassee = 'DATE_PASSEE';
  static const dateTropLointaine = 'DATE_TROP_LOINTAINE';
  static const placesInvalides = 'PLACES_INVALIDES';
  static const prixInvalide = 'PRIX_INVALIDE';
}

/// Code de la règle non respectée (mêmes codes que le serveur), ou `null` si tout va bien.
String? reglePublicationEnfreinte({
  required Lieu depart,
  required Lieu arrivee,
  required DateTime dateHeure,
  required int places,
  required double prix,
  DateTime? maintenant,
}) {
  final n = maintenant ?? DateTime.now();
  const distance = Distance();
  final ecart = distance(
    LatLng(depart.latitude, depart.longitude),
    LatLng(arrivee.latitude, arrivee.longitude),
  );
  if (ecart < distanceMinMetres) return CodeRegle.lieuxTropProches;
  if (dateHeure.isBefore(n)) return CodeRegle.datePassee;
  if (dateHeure.isAfter(n.add(const Duration(days: joursMax + 1)))) {
    return CodeRegle.dateTropLointaine;
  }
  if (places < 1 || places > placesMax) return CodeRegle.placesInvalides;
  if (prix.isNaN || prix < 0 || prix > prixMax) return CodeRegle.prixInvalide;
  return null;
}

/// Message pour un code de règle (renvoyé par le serveur ou trouvé avant l'envoi).
String? messageRegle(String? code) => switch (code) {
  CodeRegle.datePassee => tr(
    "L'heure de départ est déjà passée. Choisissez une heure à venir.",
  ),
  CodeRegle.dateTropLointaine => tr(
    'Le départ doit avoir lieu dans les 60 prochains jours.',
  ),
  CodeRegle.dateInvalide => tr("L'heure de départ n'est pas valide."),
  CodeRegle.placesInvalides => tr(
    'Le nombre de places doit être entre 1 et 8.',
  ),
  CodeRegle.prixInvalide => tr(
    'Le prix par place doit être entre 0 et 200 DT.',
  ),
  CodeRegle.lieuInvalide => tr(
    'Départ ou arrivée invalide. Choisissez-les à nouveau.',
  ),
  CodeRegle.lieuxTropProches => tr("Le départ et l'arrivée sont trop proches."),
  _ => null,
};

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
        return messageRegle(erreur.message) ??
            tr('Informations du trajet incomplètes.');
    }
  }
  return tr('Une erreur est survenue. Réessayez.');
}
