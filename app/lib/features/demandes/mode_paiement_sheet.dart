// Responsable : Dev C (Hedi & Youssef)
// Fenêtre « Mode de paiement » ouverte quand le passager choisit une offre.
// Contrat avec Dev B : la page Offres appelle simplement showModePaiementSheet(context, trajet).
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/models.dart';

Future<void> showModePaiementSheet(BuildContext context, Trajet trajet) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: CargoColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mode de paiement', style: CargoTheme.display(22)),
          const SizedBox(height: 8),
          // TODO(Dev C): choix Espèces / Carte bancaire puis Backend.creerDemande().
          const Text(
            'À développer par : Dev C (Hedi & Youssef)',
            style: TextStyle(color: CargoColors.go),
          ),
          const SizedBox(height: 20),
          CargoButton(
            label: 'Envoyer la demande',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
