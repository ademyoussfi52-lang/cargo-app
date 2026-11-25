// Responsable : Dev A (Adem)
// Écran : Mon profil (onglet « Profil »).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/services/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../auth/auth_service.dart';
import 'profil_public.dart';
import 'widgets/profil_vue.dart';

Future<ProfilPublic> chargerProfilServeur(String? id) async =>
    ProfilPublic.fromJson(await Backend.instance.profilPublic(id));

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key, this.charger, this.deconnecter});

  /// Injectables pour les tests.
  final ChargerProfil? charger;
  final Future<void> Function()? deconnecter;

  Future<void> _seDeconnecter(BuildContext context) async {
    await (deconnecter ?? AuthService.instance.deconnecter)();
    if (context.mounted) context.go(Routes.connexion);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CargoColors.bg,
        surfaceTintColor: Colors.transparent,
        title: Text('Profil', style: CargoTheme.display(24)),
      ),
      body: SafeArea(
        top: false,
        child: ProfilChargeur(
          charger: charger ?? chargerProfilServeur,
          id: null,
          builder: (context, p) => ProfilVue(
            profil: p,
            actions: [
              if (!p.estVerifie) ...[
                const _CarteVerification(),
                const SizedBox(height: 16),
              ],
              CargoButton(
                label: 'Se déconnecter',
                danger: true,
                onPressed: () => _seDeconnecter(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteVerification extends StatelessWidget {
  const _CarteVerification();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CargoColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x662FE07A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pour publier un trajet',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ajoutez votre CIN et votre permis (recto et verso). Les passagers verront que votre identité est vérifiée.',
            style: TextStyle(
              color: CargoColors.text2,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          CargoButton(
            label: 'Vérifier mon identité',
            onPressed: () => context.push(Routes.verification),
          ),
        ],
      ),
    );
  }
}
