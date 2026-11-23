// Responsable : Dev C (Hedi & Youssef)
// Données fictives de l'étape 1 (interfaces statiques). Remplacées par le backend à l'étape 3 (#20).
import '../../models/models.dart';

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
