// Responsable : Dev A (Adem)
// Écran : Connexion — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class ConnexionPage extends StatelessWidget {
  const ConnexionPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Dev A): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Connexion',
      owner: 'Dev A (Adem)',
      notes: 'Téléphone + mot de passe (Firebase Auth). Boutons « Se connecter » et « Créer un compte ».',
    );
  }
}
