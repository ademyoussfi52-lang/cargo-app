// Responsable : Dev A (Adem)
// Profil tel que les autres le voient (réponse de la fonction serveur `profilPublic`).
// Jamais le numéro de téléphone.

class AvisRecu {
  const AvisRecu({
    required this.auteur,
    required this.note,
    required this.commentaire,
    required this.date,
  });

  final String auteur; // « Hedi T. »
  final int note; // 1 à 5
  final String commentaire;
  final DateTime? date;

  factory AvisRecu.fromJson(Map<String, dynamic> j) => AvisRecu(
    auteur: j['auteur'] as String,
    note: (j['note'] as num).toInt(),
    commentaire: (j['commentaire'] ?? '') as String,
    date: j['date'] == null ? null : DateTime.parse(j['date'] as String),
  );

  Map<String, dynamic> toJson() => {
    'auteur': auteur,
    'note': note,
    'commentaire': commentaire,
    'date': date?.toIso8601String(),
  };
}

class ProfilPublic {
  const ProfilPublic({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.estVerifie,
    required this.noteMoyenne,
    required this.nbAvis,
    required this.nbTrajets,
    required this.membreDepuis,
    required this.avis,
  });

  final String id;
  final String nom;
  final String prenom;
  final bool estVerifie;
  final double noteMoyenne;
  final int nbAvis;
  final int nbTrajets;
  final DateTime membreDepuis;
  final List<AvisRecu> avis;

  String get nomComplet => '$prenom $nom'.trim();

  String get initiales => [
    prenom,
    nom,
  ].where((s) => s.isNotEmpty).map((s) => s[0].toUpperCase()).join();

  /// « 4,9 » (virgule française) ou « – » tant qu'il n'y a aucun avis.
  String get noteTexte =>
      nbAvis == 0 ? '–' : noteMoyenne.toStringAsFixed(1).replaceAll('.', ',');

  factory ProfilPublic.fromJson(Map<String, dynamic> j) => ProfilPublic(
    id: j['id'] as String,
    nom: (j['nom'] ?? '') as String,
    prenom: (j['prenom'] ?? '') as String,
    estVerifie: (j['estVerifie'] ?? false) as bool,
    noteMoyenne: ((j['noteMoyenne'] ?? 0) as num).toDouble(),
    nbAvis: ((j['nbAvis'] ?? 0) as num).toInt(),
    nbTrajets: ((j['nbTrajets'] ?? 0) as num).toInt(),
    membreDepuis: DateTime.parse(j['membreDepuis'] as String),
    avis: [
      for (final a in (j['avis'] as List? ?? const []))
        AvisRecu.fromJson(Map<String, dynamic>.from(a as Map)),
    ],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'prenom': prenom,
    'estVerifie': estVerifie,
    'noteMoyenne': noteMoyenne,
    'nbAvis': nbAvis,
    'nbTrajets': nbTrajets,
    'membreDepuis': membreDepuis.toIso8601String(),
    'avis': avis.map((a) => a.toJson()).toList(),
  };
}

/// Charge un profil : `id` null = le mien. Injectable pour les tests.
typedef ChargerProfil = Future<ProfilPublic> Function(String? id);
