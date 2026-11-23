// Responsable : Dev A (Adem)
// Écran : Créer un compte — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class InscriptionPage extends StatelessWidget {
  const InscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Dev A): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Créer un compte',
      owner: 'Dev A (Adem)',
      notes: 'Nom, prénom, téléphone, mot de passe → Firebase Auth puis Backend.creerProfil().',
    );
  }
}
