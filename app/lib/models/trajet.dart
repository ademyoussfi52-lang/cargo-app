import 'enums.dart';
import 'lieu.dart';

class Trajet {
  const Trajet({
    required this.id,
    required this.conducteurId,
    required this.conducteurNom,
    required this.conducteurNote,
    required this.conducteurNbAvis,
    required this.depart,
    required this.arrivee,
    required this.dateHeure,
    required this.placesLibres,
    required this.prixParPlace,
    required this.statut,
  });

  final String id;
  final String conducteurId;
  final String conducteurNom;
  final double conducteurNote;
  final int conducteurNbAvis;
  final Lieu depart;
  final Lieu arrivee;
  final DateTime dateHeure;
  final int placesLibres;
  final double prixParPlace;
  final StatutTrajet statut;

  String get conducteurInitiales {
    final parts = conducteurNom.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
  }

  factory Trajet.fromJson(Map<String, dynamic> j) => Trajet(
        id: j['id'] as String,
        conducteurId: j['conducteurId'] as String,
        conducteurNom: (j['conducteurNom'] ?? '') as String,
        conducteurNote: ((j['conducteurNote'] ?? 0) as num).toDouble(),
        conducteurNbAvis: ((j['conducteurNbAvis'] ?? 0) as num).toInt(),
        depart: Lieu.fromJson(Map<String, dynamic>.from(j['depart'] as Map)),
        arrivee: Lieu.fromJson(Map<String, dynamic>.from(j['arrivee'] as Map)),
        dateHeure: DateTime.parse(j['dateHeure'] as String),
        placesLibres: (j['placesLibres'] as num).toInt(),
        prixParPlace: (j['prixParPlace'] as num).toDouble(),
        statut: enumFromJson(StatutTrajet.values, j['statut'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'conducteurId': conducteurId,
        'depart': depart.toJson(),
        'arrivee': arrivee.toJson(),
        'dateHeure': dateHeure.toIso8601String(),
        'placesLibres': placesLibres,
        'prixParPlace': prixParPlace,
        'statut': statut.toJson(),
      };
}
