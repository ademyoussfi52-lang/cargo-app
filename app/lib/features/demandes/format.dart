// Responsable : Dev C (Hedi & Youssef) — petits formats d'affichage partagés par demandes et avis.
import '../../core/i18n/langue.dart';
import '../../models/models.dart';

/// Heure au format 24 h « 08:00 » (indépendant de la langue du téléphone).
String heure(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String libellePaiement(ModePaiement m) => switch (m) {
  ModePaiement.especes => tr('Espèces'),
  ModePaiement.carte => tr('Carte bancaire'),
};

/// « Hedi TRIGUI » → « HT », « Youssef » → « YO » (comme les maquettes).
String initiales(String nom) {
  final parts = nom
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    final p = parts.first;
    return p.substring(0, p.length < 2 ? p.length : 2).toUpperCase();
  }
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

/// « à l'instant », « il y a 5 min », « il y a 2 h », sinon « 01/12 ».
String depuis(DateTime date, {DateTime? maintenant}) {
  final ecart = (maintenant ?? DateTime.now()).difference(date);
  if (ecart.inMinutes < 1) return tr("à l'instant");
  if (ecart.inMinutes < 60) return tr('il y a {n} min', {'n': ecart.inMinutes});
  if (ecart.inHours < 24) return tr('il y a {n} h', {'n': ecart.inHours});
  final j = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$j/$m';
}
