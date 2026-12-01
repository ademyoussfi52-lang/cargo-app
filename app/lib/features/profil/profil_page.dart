// Responsable : Dev A (Adem)
// Écran : Mon profil (onglet « Profil »).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/choix_langue.dart';
import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/services/backend.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../auth/auth_service.dart';
import 'profil_public.dart';
import 'widgets/profil_vue.dart';

Future<ProfilPublic> chargerProfilServeur(String? id) async =>
    ProfilPublic.fromJson(await Backend.instance.profilPublic(id));

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key, this.charger, this.deconnecter});

  /// Injectables pour les tests.
  final ChargerProfil? charger;
  final Future<void> Function()? deconnecter;

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  /// Change à chaque rechargement voulu (ex. après la vérification).
  int _version = 0;

  Future<void> _seDeconnecter() async {
    await (widget.deconnecter ?? AuthService.instance.deconnecter)();
    if (mounted) context.go(Routes.connexion);
  }

  Future<void> _verifier() async {
    final verifie = await context.push<bool>(Routes.verification);
    if (verifie == true && mounted) setState(() => _version++);
  }

  @override
  Widget build(BuildContext context) {
    final charger = widget.charger;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CargoColors.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(tr('Profil'), style: CargoTheme.display(24)),
      ),
      body: SafeArea(
        bottom: false, // le profil passe sous la barre du bas
        top: false,
        child: ProfilChargeur(
          key: ValueKey(_version),
          charger: charger ?? chargerProfilServeur,
          id: null,
          builder: (context, p) => ProfilVue(
            profil: p,
            actions: [
              if (!p.estVerifie) ...[
                _CarteVerification(onVerifier: _verifier),
                const SizedBox(height: 16),
              ],
              const TuileLangue(),
              const SizedBox(height: 16),
              CargoButton(
                label: tr('Se déconnecter'),
                danger: true,
                onPressed: _seDeconnecter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteVerification extends StatelessWidget {
  const _CarteVerification({required this.onVerifier});

  final VoidCallback onVerifier;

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
          Text(
            tr('Pour publier un trajet'),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Ajoutez votre CIN et votre permis (recto et verso). Les passagers verront que votre identité est vérifiée.',
            ),
            style: TextStyle(
              color: CargoColors.text2,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          CargoButton(
            label: tr('Vérifier mon identité'),
            onPressed: onVerifier,
          ),
        ],
      ),
    );
  }
}
