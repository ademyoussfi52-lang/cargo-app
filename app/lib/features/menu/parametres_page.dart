// Responsable : Dev C (Hedi & Youssef) — page Paramètres (ouverte depuis le menu ☰).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/choix_langue.dart';
import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_service.dart';
import 'menu_widgets.dart';
import 'preferences.dart';
import 'supprimer_compte.dart';

class ParametresPage extends StatefulWidget {
  const ParametresPage({super.key, this.supprimerCompte});

  /// Suppression du compte (tests). Par défaut : [AuthService].
  final Future<void> Function(String motDePasse)? supprimerCompte;

  @override
  State<ParametresPage> createState() => _ParametresPageState();
}

class _ParametresPageState extends State<ParametresPage> {
  bool _notifications = true;

  @override
  void initState() {
    super.initState();
    lireNotifications().then((v) {
      if (mounted) setState(() => _notifications = v);
    });
  }

  void _changerNotifications(bool v) {
    setState(() => _notifications = v);
    enregistrerNotifications(v);
  }

  /// Confirmation (mot de passe), puis retour à la connexion.
  Future<void> _supprimerCompte() async {
    final routeur = GoRouter.of(context);
    final messages = ScaffoldMessenger.of(context);
    final supprime = await showSupprimerCompte(
      context,
      widget.supprimerCompte ?? AuthService.instance.supprimerCompte,
    );
    if (!supprime) return;
    routeur.go(Routes.connexion);
    messages.showSnackBar(
      SnackBar(content: Text(tr('Votre compte a été supprimé.'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageMenu(
      titre: tr('Paramètres'),
      enfants: [
        TitreSection(tr('Général')),
        GroupeReglages(
          lignes: [
            LigneReglage(
              key: const Key('reglage-langue'),
              icone: Icons.translate_rounded,
              couleurIcone: CargoColors.go,
              titre: tr('Langue'),
              valeur: langueApp.value.nom,
              onTap: () => showChoixLangue(context),
            ),
            LigneReglage(
              icone: Icons.notifications_none_rounded,
              couleurIcone: CargoColors.go,
              titre: tr('Notifications'),
              onTap: () => _changerNotifications(!_notifications),
              fin: Switch(
                key: const Key('reglage-notifications'),
                value: _notifications,
                onChanged: _changerNotifications,
              ),
            ),
          ],
        ),
        TitreSection(tr('Compte')),
        GroupeReglages(
          lignes: [
            LigneReglage(
              icone: Icons.person_outline_rounded,
              titre: tr('Mon profil'),
              onTap: () => context.go(Routes.profil),
            ),
            LigneReglage(
              icone: Icons.verified_user_outlined,
              titre: tr('Vérifier mon identité'),
              onTap: () => context.push(Routes.verification),
            ),
            LigneReglage(
              icone: Icons.key_outlined,
              titre: tr('Changer le mot de passe'),
              onTap: () => context.push(Routes.motDePasseOublie),
            ),
            LigneReglage(
              key: const Key('reglage-supprimer-compte'),
              icone: Icons.delete_forever_outlined,
              couleurIcone: CargoColors.danger,
              couleurTitre: CargoColors.danger,
              titre: tr('Supprimer le compte'),
              onTap: _supprimerCompte,
            ),
          ],
        ),
        TitreSection(tr('À propos')),
        GroupeReglages(
          lignes: [
            LigneReglage(
              icone: Icons.info_outline_rounded,
              titre: tr('À propos de CarGo'),
              onTap: () => context.push(Routes.aPropos),
            ),
            LigneReglage(
              key: const Key('reglage-conditions'),
              icone: Icons.gavel_rounded,
              titre: tr("Conditions d'utilisation"),
              onTap: () => context.push(Routes.conditions),
            ),
            LigneReglage(
              icone: Icons.tag_rounded,
              titre: tr('Version'),
              valeur: versionCargo,
            ),
          ],
        ),
      ],
    );
  }
}
