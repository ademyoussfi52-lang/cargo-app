// Responsable : Dev C (Hedi & Youssef) — données de la page « Historique » (menu ☰).
// Réponse de la fonction serveur monHistorique (functions/src/historique.ts).
import '../../core/i18n/langue.dart';
import '../../core/services/backend.dart';
import '../../models/models.dart';
import '../demandes/format.dart';

/// Un passager accepté sur un de mes trajets.
class PassagerDuTrajet {
  const PassagerDuTrajet({
    required this.id,
    required this.nom,
    required this.modePaiement,
  });

  final String id;
  final String nom;
  final ModePaiement modePaiement;

  factory PassagerDuTrajet.fromJson(Map<String, dynamic> j) => PassagerDuTrajet(
    id: j['id'] as String,
    nom: (j['nom'] ?? '') as String,
    modePaiement: enumFromJson(
      ModePaiement.values,
      j['modePaiement'] as String? ?? ModePaiement.especes.toJson(),
    ),
  );
}

/// Un trajet que j'ai publié, avec les passagers que j'ai acceptés.
class TrajetConduit {
  const TrajetConduit({required this.trajet, required this.passagers});

  final Trajet trajet;
  final List<PassagerDuTrajet> passagers;
}

/// Historique de l'utilisateur connecté, du plus récent au plus ancien.
class Historique {
  const Historique({
    this.commePassager = const [],
    this.commeConducteur = const [],
  });

  /// Mes demandes (en attente, acceptées ou refusées), chacune avec son trajet.
  final List<(Demande, Trajet)> commePassager;

  /// Mes trajets comme conducteur.
  final List<TrajetConduit> commeConducteur;

  factory Historique.fromJson(Map<dynamic, dynamic> j) {
    Map<String, dynamic> m(Object? x) => Map<String, dynamic>.from(x as Map);
    return Historique(
      commePassager: [
        for (final d in (j['passager'] ?? const []) as List)
          (Demande.fromJson(m(d)), Trajet.fromJson(m((d as Map)['trajet']))),
      ],
      commeConducteur: [
        for (final t in (j['conducteur'] ?? const []) as List)
          TrajetConduit(
            trajet: Trajet.fromJson(m(t)),
            passagers: [
              for (final p in ((t as Map)['passagers'] ?? const []) as List)
                PassagerDuTrajet.fromJson(m(p)),
            ],
          ),
      ],
    );
  }
}

typedef ChargeurHistorique = Future<Historique> Function();

/// Historique lu sur le serveur.
Future<Historique> historiqueServeur() async =>
    Historique.fromJson(await Backend.instance.monHistorique());

/// « Aujourd'hui · 07:30 », « Hier · 18:00 », « Demain · 08:00 »,
/// sinon « 30/11/2026 · 08:00 ».
String jourEtHeure(DateTime d, {DateTime? maintenant}) {
  final n = maintenant ?? DateTime.now();
  final ecart = DateTime(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime(n.year, n.month, n.day)).inDays;
  final jour = switch (ecart) {
    0 => tr("Aujourd'hui"),
    -1 => tr('Hier'),
    1 => tr('Demain'),
    _ =>
      '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/${d.year}',
  };
  return '$jour · ${heure(d)}';
}
