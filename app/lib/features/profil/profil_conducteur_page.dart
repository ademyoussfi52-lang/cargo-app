// Responsable : Dev A (Adem)
// Écran : Profil du conducteur — voir les maquettes (rendu-semaine3) et docs/REPARTITION.md.
import 'package:flutter/material.dart';

import '../../core/widgets/cargo_widgets.dart';

class ProfilConducteurPage extends StatelessWidget {
  const ProfilConducteurPage({super.key, required this.conducteurId});
  final String conducteurId;

  @override
  Widget build(BuildContext context) {
    // TODO(Dev A): remplacer ce placeholder par l'écran réel.
    return const ScreenPlaceholder(
      title: 'Profil du conducteur',
      owner: 'Dev A (Adem)',
      notes: 'Photo, nom, note moyenne, nombre d\'avis, trajets déjà notés.',
    );
  }
}
