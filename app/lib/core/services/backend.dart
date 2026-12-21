// Accès au backend : Cloud Functions « callable » (Firebase) qui parlent à MongoDB.
// L'utilisateur connecté (Firebase Auth) est transmis automatiquement.
// FICHIER PARTAGÉ — ajoutez une méthode par fonction backend, dans votre section.
import 'package:cloud_functions/cloud_functions.dart';

import '../../models/models.dart';

/// Date envoyée au serveur, en UTC (« …Z ») : sans fuseau, un serveur réglé sur un autre
/// fuseau que le téléphone enregistrerait une mauvaise heure.
String dateServeur(DateTime d) => d.toUtc().toIso8601String();

class Backend {
  Backend._();
  static final Backend instance = Backend._();

  final _fn = FirebaseFunctions.instanceFor(region: 'europe-west1');

  Future<dynamic> _call(String name, [Map<String, dynamic>? data]) async {
    final res = await _fn.httpsCallable(name).call<dynamic>(data);
    return res.data;
  }

  // ---------- Dev A · Auth / Profil / Vérification (functions/src/users.ts)
  Future<Utilisateur> monProfil() async => Utilisateur.fromJson(
    Map<String, dynamic>.from(await _call('monProfil') as Map),
  );
  Future<void> creerProfil({
    required String nom,
    required String prenom,
    required String telephone,
  }) => _call('creerProfil', {
    'nom': nom,
    'prenom': prenom,
    'telephone': telephone,
  });

  /// Crée le compte (e-mail + mot de passe) et le profil. Sans être connecté.
  Future<void> inscription({
    required String prenom,
    required String nom,
    required String telephone,
    required String email,
    required String motDePasse,
  }) => _call('inscription', {
    'prenom': prenom,
    'nom': nom,
    'telephone': telephone,
    'email': email,
    'motDePasse': motDePasse,
  });

  /// Connexion par numéro : renvoie un jeton pour `signInWithCustomToken`.
  Future<String> connexionTelephone({
    required String telephone,
    required String motDePasse,
  }) async =>
      (await _call('connexionTelephone', {
            'telephone': telephone,
            'motDePasse': motDePasse,
          }) as Map)['jeton']
          as String;

  /// Envoie le lien « nouveau mot de passe » ; renvoie l'e-mail masqué.
  Future<String> demanderNouveauMotDePasse(String identifiant) async =>
      (await _call('demanderNouveauMotDePasse', {'identifiant': identifiant})
              as Map)['email']
          as String;

  /// Supprime le compte connecté et ses données. Erreur MOT_DE_PASSE_INCORRECT si besoin.
  Future<void> supprimerCompte(String motDePasse) =>
      _call('supprimerCompte', {'motDePasse': motDePasse});

  Future<void> soumettreDocuments(Map<String, String> cheminsStorage) =>
      _call('soumettreDocuments', {'documents': cheminsStorage});

  /// Profil visible par les autres (sans téléphone). `id` null = le mien.
  /// Converti en `ProfilPublic` dans lib/features/profil.
  Future<Map<String, dynamic>> profilPublic([String? id]) async =>
      Map<String, dynamic>.from(
        await _call('profilPublic', {'id': ?id}) as Map,
      );

  // ---------- Dev B · Trajets (functions/src/trajets.ts)
  Future<List<Trajet>> listerOffres() async =>
      _trajets(await _call('listerOffres'));
  Future<List<Trajet>> rechercherTrajets(Lieu depart, Lieu arrivee) async =>
      _trajets(
        await _call('rechercherTrajets', {
          'depart': depart.toJson(),
          'arrivee': arrivee.toJson(),
        }),
      );
  Future<String> publierTrajet({
    required Lieu depart,
    required Lieu arrivee,
    required DateTime dateHeure,
    required int places,
    required double prix,
  }) async =>
      (await _call('publierTrajet', {
            'depart': depart.toJson(),
            'arrivee': arrivee.toJson(),
            'dateHeure': dateServeur(dateHeure),
            'places': places,
            'prix': prix,
          }) as Map)['id']
          as String;

  /// Un trajet par son id (écran « Notez votre trajet »).
  Future<Trajet> trajetParId(String id) async => Trajet.fromJson(
    Map<String, dynamic>.from(await _call('trajetParId', {'id': id}) as Map),
  );

  // ---------- Dev C · Demandes / Avis / Notifications (functions/src/demandes.ts, avis.ts)
  Future<String> creerDemande(String trajetId, ModePaiement mode) async =>
      (await _call('creerDemande', {
            'trajetId': trajetId,
            'modePaiement': mode.toJson(),
          }) as Map)['id']
          as String;

  /// Demandes reçues par le conducteur, chacune avec son trajet.
  Future<List<(Demande, Trajet)>> demandesRecues() async => [
    for (final d in (await _call('demandesRecues') as List))
      (
        Demande.fromJson(Map<String, dynamic>.from(d as Map)),
        Trajet.fromJson(Map<String, dynamic>.from(d['trajet'] as Map)),
      ),
  ];
  Future<void> accepterDemande(String demandeId) =>
      _call('accepterDemande', {'demandeId': demandeId});
  Future<void> refuserDemande(String demandeId) =>
      _call('refuserDemande', {'demandeId': demandeId});
  Future<void> creerAvis(String trajetId, int note, String commentaire) =>
      _call('creerAvis', {
        'trajetId': trajetId,
        'note': note,
        'commentaire': commentaire,
      });

  /// Historique (menu ☰) : { passager: [demande + trajet], conducteur: [trajet + passagers] }.
  /// Converti en `Historique` dans lib/features/menu/historique.dart.
  Future<Map<dynamic, dynamic>> monHistorique() async =>
      await _call('monHistorique') as Map;

  List<Trajet> _trajets(dynamic raw) => [
    for (final t in raw as List)
      Trajet.fromJson(Map<String, dynamic>.from(t as Map)),
  ];
}
