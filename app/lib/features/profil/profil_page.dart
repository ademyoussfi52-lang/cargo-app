// Responsable : Dev A (Adem)
// Écran : Mon profil — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Dev A): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Mon profil',
      owner: 'Dev A (Adem)',
      notes: 'Infos du compte, note moyenne / nombre d\'avis si conducteur, déconnexion.',
    );
  }
}
