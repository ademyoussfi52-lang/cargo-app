import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/i18n/choix_langue.dart';
import 'core/i18n/langue.dart';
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
  await chargerLangue();
  runApp(const CargoApp());
}

class CargoApp extends StatelessWidget {
  const CargoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Changer de langue reconstruit l'app ; en arabe, seuls les textes changent
    // (la mise en page ne s'inverse pas : voir cadreLangue).
    return ValueListenableBuilder(
      valueListenable: langueApp,
      builder: (_, langue, _) => MaterialApp.router(
        title: 'CarGo',
        debugShowCheckedModeBanner: false,
        theme: CargoTheme.dark,
        routerConfig: appRouter,
        locale: langue.locale,
        supportedLocales: [for (final l in Langue.values) l.locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: cadreLangue,
      ),
    );
  }
}
