// Mode développement local : l'app parle aux émulateurs Firebase (Auth, Functions, Storage)
// au lieu du vrai projet. Fonctionne AVANT `flutterfire configure` grâce au projet « demo-cargo ».
//
//   1. firebase emulators:start --project demo-cargo      (à la racine du dépôt)
//   2. cd app; flutter run --dart-define=EMULATEURS=true
//
// FICHIER PARTAGÉ.
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import 'trouver_pc.dart';

const bool kEmulateurs = bool.fromEnvironment('EMULATEURS');

/// Hôte des émulateurs : l'émulateur Android voit le PC via 10.0.2.2.
/// Sur un vrai téléphone : `--dart-define=EMULATEURS_HOTE=<IP du PC>` ; au démarrage, l'app
/// cherche quand même le PC sur son réseau (voir trouver_pc.dart), car l'adresse change.
String get hoteEmulateurs {
  const h = String.fromEnvironment('EMULATEURS_HOTE');
  if (h.isNotEmpty) return h;
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : 'localhost';
}

const demoOptions = FirebaseOptions(
  // Fausse clé au FORMAT valide (le SDK Android vérifie « AIza » + 39 caractères).
  // Elle ne donne accès à rien : elle sert uniquement avec les émulateurs locaux.
  apiKey: 'AIzaSy000000000000000000000000000000000',
  appId: '1:000000000000:android:0000000000000000',
  messagingSenderId: '000000000000',
  projectId: 'demo-cargo',
  storageBucket: 'demo-cargo.appspot.com',
);

Future<void> brancherEmulateurs() async {
  const surVraiTelephone = String.fromEnvironment('EMULATEURS_HOTE') != '';
  final h = surVraiTelephone ? await trouverPc(hoteEmulateurs) : hoteEmulateurs;
  await FirebaseAuth.instance.useAuthEmulator(h, 9099);
  FirebaseFunctions.instanceFor(region: 'europe-west1')
      .useFunctionsEmulator(h, 5001);
  await FirebaseStorage.instance.useStorageEmulator(h, 9199);
  debugPrint('CarGo : émulateurs Firebase sur $h');
}
