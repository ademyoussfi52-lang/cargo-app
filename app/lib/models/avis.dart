class Avis {
  const Avis({
    required this.id,
    required this.passagerId,
    required this.trajetId,
    required this.note,
    required this.commentaire,
    required this.date,
  });

  final String id;
  final String passagerId;
  final String trajetId;
  final int note; // 1..5
  final String commentaire;
  final DateTime date;

  factory Avis.fromJson(Map<String, dynamic> j) => Avis(
        id: j['id'] as String,
        passagerId: j['passagerId'] as String,
        trajetId: j['trajetId'] as String,
        note: (j['note'] as num).toInt(),
        commentaire: (j['commentaire'] ?? '') as String,
        date: DateTime.parse(j['date'] as String),
      );
}
