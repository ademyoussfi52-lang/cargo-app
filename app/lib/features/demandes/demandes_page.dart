// Responsable : Dev C (Hedi & Youssef)
// Écran : Demandes — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class DemandesPage extends StatelessWidget {
  const DemandesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Dev C): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Demandes',
      owner: 'Dev C (Hedi & Youssef)',
      notes: 'Demandes reçues (conducteur) : passager, trajet, prix, paiement → Accepter / Refuser.',
    );
  }
}
