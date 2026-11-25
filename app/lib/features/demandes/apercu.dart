// Responsable : Dev C (Hedi & Youssef)
// Aperçu des écrans Dev C sans passer par la connexion ni les offres (pas encore faites).
//   cd app; flutter run -d chrome -t lib/features/demandes/apercu.dart
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../avis/notation_page.dart';
import 'demandes_page.dart';
import 'donnees_fictives.dart';
import 'mode_paiement_sheet.dart';

void main() => runApp(const ApercuDevC());

class ApercuDevC extends StatelessWidget {
  const ApercuDevC({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CarGo — aperçu Dev C',
      debugShowCheckedModeBanner: false,
      theme: CargoTheme.dark,
      home: const _Menu(),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aperçu Dev C'),
        backgroundColor: CargoColors.bg,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.payments_outlined, color: CargoColors.go),
            title: const Text('Feuille « Mode de paiement » (#12)'),
            onTap: () => showModePaiementSheet(context, trajetFictif),
          ),
          ListTile(
            leading: const Icon(
              Icons.chat_bubble_outline,
              color: CargoColors.go,
            ),
            title: const Text('Écran « Demandes reçues » (#13)'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const DemandesPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline, color: CargoColors.go),
            title: const Text('Écran « Notez votre trajet » (#14)'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => NotationPage(trajetId: trajetFictif.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
