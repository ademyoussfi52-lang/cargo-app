// Mode démo sur un vrai téléphone : retrouver le PC qui fait tourner les émulateurs Firebase.
// Le partage de connexion d'Android tire une NOUVELLE adresse à chaque activation : l'adresse
// mise à la compilation (EMULATEURS_HOTE) ne suffit pas. Au démarrage, on essaie donc les
// adresses connues, puis toutes les adresses du réseau local du téléphone (partage de connexion
// ou Wi-Fi) jusqu'à trouver celle qui répond sur le port de l'émulateur Auth (9099).
//
// FICHIER PARTAGÉ.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Port de l'émulateur Auth : s'il répond, c'est le PC de la démo.
const portPc = 9099;
const _cle = 'adresse_pc_demo';

/// Interfaces des données mobiles et des VPN : jamais le PC.
final _horsReseauLocal = RegExp(
  r'^(lo|rmnet|r_rmnet|ccmni|seth|pdp|clat|v4-|tun|ppp|dummy|ifb|ip6)',
);

/// Adresses du téléphone sur ses réseaux locaux (Wi-Fi, partage de connexion).
/// [interfaces] : nom → adresses IPv4.
List<String> reseauxLocaux(Map<String, List<String>> interfaces) => [
  for (final MapEntry(key: nom, value: adresses) in interfaces.entries)
    if (!_horsReseauLocal.hasMatch(nom))
      for (final a in adresses)
        if (_estPrivee(a)) a,
];

bool _estPrivee(String ip) {
  final o = ip.split('.').map(int.tryParse).toList();
  if (o.length != 4 || o.contains(null)) return false;
  return o[0] == 10 ||
      (o[0] == 172 && o[1]! >= 16 && o[1]! <= 31) ||
      (o[0] == 192 && o[1] == 168);
}

/// Les adresses [connues] d'abord, une par une ; sinon toutes les adresses voisines
/// (même /24) de chaque adresse du téléphone, en parallèle. Null si rien ne répond.
Future<String?> chercherHote({
  required List<String> connues,
  required List<String> adressesDuTelephone,
  required Future<bool> Function(String ip) repond,
}) async {
  for (final ip in connues.toSet()) {
    if (await repond(ip)) return ip;
  }
  final voisines = <String>{
    for (final moi in adressesDuTelephone)
      for (var i = 1; i <= 254; i++)
        '${moi.substring(0, moi.lastIndexOf('.'))}.$i',
  }..removeAll([...adressesDuTelephone, ...connues]);
  if (voisines.isEmpty) return null;

  final trouve = Completer<String?>();
  var restants = voisines.length;
  for (final ip in voisines) {
    repond(ip).then((ok) {
      restants--;
      if (trouve.isCompleted) return;
      if (ok) {
        trouve.complete(ip);
      } else if (restants == 0) {
        trouve.complete(null);
      }
    });
  }
  return trouve.future;
}

Future<bool> _repond(String ip, Duration delai) async {
  try {
    (await Socket.connect(ip, portPc, timeout: delai)).destroy();
    return true;
  } catch (_) {
    return false;
  }
}

/// Adresse du PC pour ce démarrage. [compilee] : celle de `EMULATEURS_HOTE`.
/// Si rien ne répond (PC pas encore lancé), on garde la dernière connue.
Future<String> trouverPc(String compilee) async {
  final prefs = await SharedPreferences.getInstance();
  final derniere = prefs.getString(_cle);
  final interfaces = <String, List<String>>{};
  try {
    for (final i in await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    )) {
      interfaces[i.name] = [for (final a in i.addresses) a.address];
    }
  } catch (e) {
    debugPrint('CarGo : interfaces réseau illisibles ($e)');
  }
  final hote = await chercherHote(
    connues: [?derniere, compilee],
    adressesDuTelephone: reseauxLocaux(interfaces),
    repond: (ip) => _repond(
      ip,
      Duration(milliseconds: ip == derniere || ip == compilee ? 700 : 1500),
    ),
  );
  if (hote == null) {
    debugPrint('CarGo : PC introuvable sur ${interfaces.keys}');
    return derniere ?? compilee;
  }
  await prefs.setString(_cle, hote);
  return hote;
}
