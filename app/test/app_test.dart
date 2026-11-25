import 'package:cargo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Les enums se sérialisent comme dans MongoDB', () {
    expect(StatutDemande.enAttente.toJson(), 'EN_ATTENTE');
    expect(enumFromJson(ModePaiement.values, 'CARTE'), ModePaiement.carte);
  });

  test('Trajet.fromJson calcule les initiales du conducteur', () {
    final t = Trajet.fromJson({
      'id': 't1',
      'conducteurId': 'c1',
      'conducteurNom': 'Youssef Jmail',
      'depart': {'adresse': 'Ariana', 'latitude': 36.86, 'longitude': 10.19},
      'arrivee': {'adresse': "SUP'COM", 'latitude': 36.89, 'longitude': 10.19},
      'dateHeure': '2026-12-01T08:00:00.000',
      'placesLibres': 3,
      'prixParPlace': 4,
      'statut': 'PUBLIE',
    });
    expect(t.conducteurInitiales, 'YJ');
    expect(t.statut, StatutTrajet.publie);
  });
}
