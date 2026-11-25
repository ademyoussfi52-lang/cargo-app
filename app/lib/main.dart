import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/services/emulateurs.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kEmulateurs) {
      await Firebase.initializeApp(options: demoOptions);
      await brancherEmulateurs();
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    // Tant que `flutterfire configure` n'a pas été lancé, l'interface reste utilisable.
    debugPrint('Firebase non configuré : $e');
  }
  runApp(const CargoApp());
}

class CargoApp extends StatelessWidget {
  const CargoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CarGo',
      debugShowCheckedModeBanner: false,
      theme: CargoTheme.dark,
      routerConfig: appRouter,
    );
  }
}
