// Responsable : Dev A (Adem)
// Écran : Profil d'un conducteur (ouvert depuis une offre).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import 'profil_page.dart' show chargerProfilServeur;
import 'profil_public.dart';
import 'widgets/profil_vue.dart';

class ProfilConducteurPage extends StatelessWidget {
  const ProfilConducteurPage({
    super.key,
    required this.conducteurId,
    this.charger,
  });

  final String conducteurId;

  /// Injectable pour les tests.
  final ChargerProfil? charger;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CargoColors.bg,
        surfaceTintColor: Colors.transparent,
        leading: context.canPop()
            ? IconButton(
                tooltip: tr('Retour'),
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => context.pop(),
              )
            : null,
        title: Text(tr('Profil'), style: CargoTheme.display(24)),
      ),
      body: SafeArea(
        top: false,
        child: ProfilChargeur(
          charger: charger ?? chargerProfilServeur,
          id: conducteurId,
          builder: (context, p) => ProfilVue(profil: p),
        ),
      ),
    );
  }
}
