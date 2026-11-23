// Responsable : Dev C (Hedi & Youssef)
// Écran : Notez votre trajet — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class NotationPage extends StatelessWidget {
  const NotationPage({super.key, required this.trajetId});
  final String trajetId;

  @override
  Widget build(BuildContext context) {
    // TODO(Dev C): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Notez votre trajet',
      owner: 'Dev C (Hedi & Youssef)',
      notes: '1 à 5 étoiles + commentaire → Backend.creerAvis().',
    );
  }
}
