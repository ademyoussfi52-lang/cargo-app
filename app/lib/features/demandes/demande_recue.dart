// Responsable : Dev C (Hedi & Youssef)
// Une demande reçue par le conducteur + le trajet concerné (pour afficher départ, arrivée, heure).
import '../../models/models.dart';

class DemandeRecue {
  const DemandeRecue({required this.demande, required this.trajet});
  final Demande demande;
  final Trajet trajet;

  DemandeRecue avecStatut(StatutDemande statut) => DemandeRecue(
    demande: Demande(
      id: demande.id,
      trajetId: demande.trajetId,
      passagerId: demande.passagerId,
      passagerNom: demande.passagerNom,
      date: demande.date,
      statut: statut,
      modePaiement: demande.modePaiement,
    ),
    trajet: trajet,
  );
}
