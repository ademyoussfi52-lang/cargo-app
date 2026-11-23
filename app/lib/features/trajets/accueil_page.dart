// Responsable : Dev B (Mouhamed Ali)
// Écran : Accueil — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Dev B): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Accueil',
      owner: 'Dev B (Mouhamed Ali)',
      notes: 'Carte + fiche glissante. Sélecteur « Chercher un trajet » / « Publier un trajet » (départ, arrivée, heure, places, prix).',
    );
  }
}
