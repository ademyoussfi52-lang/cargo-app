// Responsable : Dev C (Hedi & Youssef)
// Données fictives de l'étape 1 (interfaces statiques). Remplacées par le backend à l'étape 3 (#20).
import '../../models/models.dart';
import 'demande_recue.dart';

final trajetFictif = Trajet(
  id: 'trajet-demo',
  conducteurId: 'conducteur-demo',
  conducteurNom: 'Youssef',
  conducteurNote: 4.9,
  conducteurNbAvis: 211,
  depart: const Lieu(adresse: 'Ariana', latitude: 36.8625, longitude: 10.1956),
  arrivee: const Lieu(
    adresse: "Campus SUP'COM",
    latitude: 36.8919,
    longitude: 10.1897,
  ),
  dateHeure: DateTime(2026, 12, 1, 8, 0),
  placesLibres: 2,
  prixParPlace: 4,
  statut: StatutTrajet.publie,
);

final _trajetLac = Trajet(
  id: 'trajet-lac',
  conducteurId: 'moi',
  conducteurNom: 'Moi',
  conducteurNote: 4.8,
  conducteurNbAvis: 12,
  depart: const Lieu(
    adresse: 'Ben Arous',
    latitude: 36.7531,
    longitude: 10.2189,
  ),
  arrivee: const Lieu(adresse: 'Lac 2', latitude: 36.8450, longitude: 10.2720),
  dateHeure: DateTime(2026, 12, 1, 7, 30),
  placesLibres: 3,
  prixParPlace: 5,
  statut: StatutTrajet.publie,
);

/// Demandes reçues par le conducteur connecté (écran « Demandes »).
List<DemandeRecue> demandesFictives() => [
  DemandeRecue(
    demande: Demande(
      id: 'd1',
      trajetId: _trajetLac.id,
      passagerId: 'p1',
      passagerNom: 'Hedi TRIGUI',
      date: DateTime.now(),
      statut: StatutDemande.enAttente,
      modePaiement: ModePaiement.especes,
    ),
    trajet: _trajetLac,
  ),
  DemandeRecue(
    demande: Demande(
      id: 'd2',
      trajetId: _trajetLac.id,
      passagerId: 'p2',
      passagerNom: 'Youssef Jmail',
      date: DateTime.now().subtract(const Duration(minutes: 25)),
      statut: StatutDemande.enAttente,
      modePaiement: ModePaiement.carte,
    ),
    trajet: _trajetLac,
  ),
  DemandeRecue(
    demande: Demande(
      id: 'd3',
      trajetId: _trajetLac.id,
      passagerId: 'p3',
      passagerNom: 'Mouhamed Ali',
      date: DateTime.now().subtract(const Duration(hours: 3)),
      statut: StatutDemande.acceptee,
      modePaiement: ModePaiement.especes,
    ),
    trajet: _trajetLac,
  ),
];
