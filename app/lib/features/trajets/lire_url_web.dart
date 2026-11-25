// Responsable : Dev B (Mouhamed Ali)
// Version web : pas de client HTTP sans dépendance en plus → l'Accueil garde le tracé
// à vol d'oiseau. (Ajouter le paquet `http` au pubspec — fichier partagé — pour l'activer.)
Future<String> lireUrlParDefaut(Uri uri) =>
    Future.error(UnsupportedError("Itinéraire routier non disponible sur le web."));
