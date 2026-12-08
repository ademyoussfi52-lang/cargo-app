// Responsable : Dev C (Hedi & Youssef) — menu ☰ de gauche (comme Facebook / Instagram).
// Le cadre des onglets (core/router/app_router.dart) porte le menu ; chaque onglet
// met un [BoutonMenu] en haut à gauche pour l'ouvrir.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_service.dart';
import 'menu_widgets.dart';
import 'preferences.dart';

/// Le Scaffold au-dessus de [context] qui a un menu (le cadre des onglets), s'il existe.
/// Chaque onglet a son propre Scaffold : on remonte jusqu'à celui qui porte le menu.
ScaffoldState? _cadreAvecMenu(BuildContext context) {
  ScaffoldState? cadre;
  context.visitAncestorElements((e) {
    if (e is StatefulElement && e.state is ScaffoldState) {
      final s = e.state as ScaffoldState;
      if (s.hasDrawer) {
        cadre = s;
        return false;
      }
    }
    return true;
  });
  return cadre;
}

/// Bouton ☰ en haut à gauche d'un onglet. Invisible s'il n'y a pas de menu autour
/// (ex. une page testée seule).
class BoutonMenu extends StatelessWidget {
  const BoutonMenu({super.key});

  @override
  Widget build(BuildContext context) {
    if (_cadreAvecMenu(context) == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: BoutonRond(
        key: const Key('bouton-menu'),
        icone: Icons.menu_rounded,
        libelle: tr('Ouvrir le menu'),
        onPressed: () => _cadreAvecMenu(context)?.openDrawer(),
      ),
    );
  }
}

/// Contenu du menu de gauche.
class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key, this.deconnecter});

  /// Déconnexion (tests). Par défaut : [AuthService].
  final Future<void> Function()? deconnecter;

  @override
  Widget build(BuildContext context) {
    // Ferme le menu, puis ouvre la page demandée.
    void aller(String route, {bool remplacer = false}) {
      final routeur = GoRouter.of(context);
      Navigator.of(context).pop();
      remplacer ? routeur.go(route) : routeur.push(route);
    }

    Future<void> seDeconnecter() async {
      final routeur = GoRouter.of(context);
      await (deconnecter ?? AuthService.instance.deconnecter)();
      routeur.go(Routes.connexion);
    }

    return Drawer(
      width: 304,
      backgroundColor: const Color(0xFF12161C), // CargoColors.surface, opaque
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(32)),
        side: BorderSide(color: Color(0x2EFFFFFF)),
      ),
      child: SafeArea(
        // Défile sur un petit écran ; sinon « Se déconnecter » reste en bas.
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 0, 18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: 'Car',
                                children: [
                                  TextSpan(
                                    text: 'Go',
                                    style: CargoTheme.display(
                                      28,
                                      color: CargoColors.go,
                                    ),
                                  ),
                                ],
                              ),
                              style: CargoTheme.display(28),
                            ),
                          ),
                          BoutonRond(
                            key: const Key('fermer-menu'),
                            icone: Icons.close_rounded,
                            libelle: tr('Fermer le menu'),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                    GroupeReglages(
                      lignes: [
                        ListTile(
                          key: const Key('menu-profil'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          leading: const CircleAvatar(
                            radius: 22,
                            backgroundColor: Color(0x292FE07A),
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: CargoColors.go,
                            ),
                          ),
                          title: Text(
                            tr('Mon profil'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            tr('Voir et modifier'),
                            style: const TextStyle(color: CargoColors.text2),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: CargoColors.muted,
                          ),
                          onTap: () => aller(Routes.profil, remplacer: true),
                        ),
                      ],
                    ),
                    _Rubrique(
                      cle: 'menu-historique',
                      icone: Icons.history_rounded,
                      titre: tr('Historique'),
                      onTap: () => aller(Routes.historique),
                    ),
                    _Rubrique(
                      cle: 'menu-parametres',
                      icone: Icons.settings_outlined,
                      titre: tr('Paramètres'),
                      onTap: () => aller(Routes.parametres),
                    ),
                    _Rubrique(
                      cle: 'menu-guide',
                      icone: Icons.menu_book_outlined,
                      titre: tr('Comment utiliser CarGo'),
                      onTap: () => aller(Routes.guide),
                    ),
                    _Rubrique(
                      cle: 'menu-aide',
                      icone: Icons.help_outline_rounded,
                      titre: tr('Aide et questions'),
                      onTap: () => aller(Routes.aide),
                    ),
                    _Rubrique(
                      cle: 'menu-a-propos',
                      icone: Icons.info_outline_rounded,
                      titre: tr('À propos de CarGo'),
                      onTap: () => aller(Routes.aPropos),
                    ),
                    const Spacer(),
                    const Divider(height: 17, color: Color(0x1AFFFFFF)),
                    _Rubrique(
                      cle: 'menu-deconnexion',
                      icone: Icons.logout_rounded,
                      titre: tr('Se déconnecter'),
                      couleur: CargoColors.danger,
                      onTap: seDeconnecter,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                      child: Text(
                        tr("Version {v} · Projet SUP'COM 2026-2027", {
                          'v': versionCargo,
                        }),
                        style: const TextStyle(
                          color: CargoColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rubrique extends StatelessWidget {
  const _Rubrique({
    required this.cle,
    required this.icone,
    required this.titre,
    required this.onTap,
    this.couleur,
  });

  final String cle;
  final IconData icone;
  final String titre;
  final VoidCallback onTap;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: Key(cle),
      minTileHeight: 52,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Icon(icone, color: couleur ?? CargoColors.text2),
      title: Text(
        titre,
        style: TextStyle(
          fontSize: 16,
          fontWeight: couleur == null ? FontWeight.w500 : FontWeight.w600,
          color: couleur ?? CargoColors.text,
        ),
      ),
      onTap: onTap,
    );
  }
}
