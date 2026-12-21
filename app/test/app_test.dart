import 'package:cargo/core/services/backend.dart';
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

  // Le serveur envoie les dates en UTC (« …Z ») : l'écran doit montrer l'heure du téléphone.
  // « isUtc » est vérifié pour que le test échoue aussi sur un PC réglé en UTC (CI).
  test('Les dates du serveur (UTC) sont lues en heure locale', () {
    const recu = '2026-12-21T18:45:00.000Z';
    final attendu = DateTime.utc(2026, 12, 21, 18, 45);
    final lieu = {'adresse': 'Ariana', 'latitude': 36.86, 'longitude': 10.19};
    final dates = {
      'trajet': Trajet.fromJson({
        'id': 't1',
        'conducteurId': 'c1',
        'depart': lieu,
        'arrivee': lieu,
        'dateHeure': recu,
        'placesLibres': 3,
        'prixParPlace': 4,
        'statut': 'PUBLIE',
      }).dateHeure,
      'demande': Demande.fromJson({
        'id': 'd1',
        'trajetId': 't1',
        'passagerId': 'p1',
        'date': recu,
        'statut': 'EN_ATTENTE',
        'modePaiement': 'CARTE',
      }).date,
      'avis': Avis.fromJson({
        'id': 'a1',
        'trajetId': 't1',
        'passagerId': 'p1',
        'note': 5,
        'date': recu,
      }).date,
    };
    dates.forEach((nom, date) {
      expect(date.isUtc, isFalse, reason: nom);
      expect(date.isAtSameMomentAs(attendu), isTrue, reason: nom);
    });
  });

  test('Une date envoyée au serveur précise son fuseau (UTC)', () {
    final choisie = DateTime(2026, 12, 21, 19, 45); // heure du téléphone
    final envoyee = dateServeur(choisie);
    expect(envoyee, endsWith('Z'));
    expect(DateTime.parse(envoyee).isAtSameMomentAs(choisie), isTrue);
  });
}
