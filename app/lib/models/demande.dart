import 'enums.dart';

class Demande {
  const Demande({
    required this.id,
    required this.trajetId,
    required this.passagerId,
    required this.passagerNom,
    required this.date,
    required this.statut,
    required this.modePaiement,
  });

  final String id;
  final String trajetId;
  final String passagerId;
  final String passagerNom;
  final DateTime date;
  final StatutDemande statut;
  final ModePaiement modePaiement;

  factory Demande.fromJson(Map<String, dynamic> j) => Demande(
        id: j['id'] as String,
        trajetId: j['trajetId'] as String,
        passagerId: j['passagerId'] as String,
        passagerNom: (j['passagerNom'] ?? '') as String,
        date: DateTime.parse(j['date'] as String),
        statut: enumFromJson(StatutDemande.values, j['statut'] as String),
        modePaiement: enumFromJson(ModePaiement.values, j['modePaiement'] as String),
      );
}
