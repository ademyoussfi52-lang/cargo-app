// Responsable : Dev A (Adem)
// Écran : Vérification conducteur — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class VerificationPage extends StatelessWidget {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Dev A): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Vérification conducteur',
      owner: 'Dev A (Adem)',
      notes: '1re publication uniquement : photos CIN + permis (recto/verso) → Firebase Storage → Backend.soumettreDocuments().',
    );
  }
}
