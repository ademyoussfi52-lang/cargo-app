// Responsable : Dev B (Mouhamed Ali)
// Écran : Carte — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class CartePage extends StatelessWidget {
  const CartePage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Dev B): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Carte',
      owner: 'Dev B (Mouhamed Ali)',
      notes: 'flutter_map (OpenStreetMap) : poser 2 repères (vert départ, bleu arrivée) et tracer le trajet.',
    );
  }
}
