// Responsable : Dev B (Mouhamed Ali)
// Écran : Offres de trajet — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class OffresPage extends StatelessWidget {
  const OffresPage({super.key, this.pourMonTrajet = false});
  final bool pourMonTrajet;

  @override
  Widget build(BuildContext context) {
    // TODO(Dev B): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Offres de trajet',
      owner: 'Dev B (Mouhamed Ali)',
      notes: 'Sélecteur « Toutes » / « Pour mon trajet ». Toucher une offre → Dev C : showModePaiementSheet().',
    );
  }
}
