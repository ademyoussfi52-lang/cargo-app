import 'package:cargo/core/services/trouver_pc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Trouver le PC (partage de connexion, sans câble)', () {
    test('essaie d\'abord les adresses connues, sans tout parcourir', () async {
      final essais = <String>[];
      final hote = await chercherHote(
        connues: ['10.0.0.9', '10.248.236.18'],
        adressesDuTelephone: ['10.248.236.158'],
        repond: (ip) async {
          essais.add(ip);
          return ip == '10.248.236.18';
        },
      );
      expect(hote, '10.248.236.18');
      expect(essais, ['10.0.0.9', '10.248.236.18']);
    });

    test(
      'sinon parcourt le réseau du téléphone (sauf lui-même) et trouve le PC',
      () async {
        final essais = <String>{};
        final hote = await chercherHote(
          connues: ['10.248.236.18'], // ancienne adresse : partage relancé
          adressesDuTelephone: ['10.61.12.158'],
          repond: (ip) async {
            essais.add(ip);
            return ip == '10.61.12.40';
          },
        );
        expect(hote, '10.61.12.40');
        expect(essais, contains('10.61.12.1'));
        expect(essais, contains('10.61.12.254'));
        expect(essais, isNot(contains('10.61.12.158')));
      },
    );

    test('personne ne répond : null', () async {
      expect(
        await chercherHote(
          connues: ['10.0.0.9'],
          adressesDuTelephone: ['192.168.43.1'],
          repond: (_) async => false,
        ),
        isNull,
      );
    });

    test(
      'garde le Wi-Fi et le partage de connexion, pas les données mobiles',
      () {
        expect(
          reseauxLocaux({
            'lo': ['127.0.0.1'],
            'ccmni1': ['100.88.105.179'], // données mobiles (Honor)
            'rmnet_data0': ['10.12.4.7'], // données mobiles (autres marques)
            'softap0': ['10.248.236.158'], // partage de connexion
            'wlan0': ['192.168.1.20'], // Wi-Fi
            'tun0': ['10.8.0.2'], // VPN
          }),
          ['10.248.236.158', '192.168.1.20'],
        );
      },
    );
  });
}
