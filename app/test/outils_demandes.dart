// Trajet d'exemple pour les tests des écrans Demandes, Mode de paiement et Notation.
import 'package:cargo/models/models.dart';
import 'package:cloud_functions/cloud_functions.dart';

final trajetExemple = Trajet(
  id: 'trajet-1',
  conducteurId: 'conducteur-1',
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

/// Erreur renvoyée par une Cloud Function (code + message du serveur).
FirebaseFunctionsException erreurServeur(String code, [String? message]) =>
    FirebaseFunctionsException(code: code, message: message ?? code);
