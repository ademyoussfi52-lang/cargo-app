// Responsable : Dev C (Hedi & Youssef) — petits formats d'affichage partagés par demandes et avis.
import '../../models/models.dart';

/// Heure au format 24 h « 08:00 » (indépendant de la langue du téléphone).
String heure(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String libellePaiement(ModePaiement m) => switch (m) {
  ModePaiement.especes => 'Espèces',
  ModePaiement.carte => 'Carte bancaire',
};

/// « Hedi TRIGUI » → « HT ».
String initiales(String nom) {
  final parts = nom.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}
