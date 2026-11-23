/// Un même compte peut être passager et conducteur : les champs « conducteur »
/// (estVerifie, noteMoyenne, nbAvis) n'ont de sens que s'il a publié un trajet.
class Utilisateur {
  const Utilisateur({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    this.photo,
    this.estVerifie = false,
    this.noteMoyenne = 0,
    this.nbAvis = 0,
  });

  final String id; // = uid Firebase Auth
  final String nom;
  final String prenom;
  final String telephone;
  final String? photo;
  final bool estVerifie;
  final double noteMoyenne;
  final int nbAvis;

  String get nomComplet => '$prenom $nom';

  factory Utilisateur.fromJson(Map<String, dynamic> j) => Utilisateur(
        id: j['id'] as String,
        nom: j['nom'] as String,
        prenom: j['prenom'] as String,
        telephone: j['telephone'] as String,
        photo: j['photo'] as String?,
        estVerifie: (j['estVerifie'] ?? false) as bool,
        noteMoyenne: ((j['noteMoyenne'] ?? 0) as num).toDouble(),
        nbAvis: ((j['nbAvis'] ?? 0) as num).toInt(),
      );
}
