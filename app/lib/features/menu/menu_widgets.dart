// Responsable : Dev C (Hedi & Youssef) — éléments communs des pages du menu ☰.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/verre_liquide.dart';

/// Bouton rond en verre liquide avec une icône (☰, Retour…).
class BoutonRond extends StatelessWidget {
  const BoutonRond({
    super.key,
    required this.icone,
    required this.libelle,
    required this.onPressed,
  });

  final IconData icone;

  /// Lu par le lecteur d'écran et affiché en appui long.
  final String libelle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return VerreLiquide(
      borderRadius: const BorderRadius.all(Radius.circular(99)),
      child: SizedBox.square(
        dimension: 48,
        child: IconButton(
          tooltip: libelle,
          onPressed: onPressed,
          icon: Icon(icone, color: CargoColors.text, size: 24),
        ),
      ),
    );
  }
}

/// Page ouverte depuis le menu : bouton Retour, grand titre, puis [enfants].
class PageMenu extends StatelessWidget {
  const PageMenu({super.key, required this.titre, required this.enfants});

  final String titre;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(
              children: [
                BoutonRond(
                  key: const Key('retour'),
                  icone: Icons.arrow_back_rounded,
                  libelle: tr('Retour'),
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    titre,
                    style: CargoTheme.display(22),
                    maxLines: 2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ...enfants,
          ],
        ),
      ),
    );
  }
}

/// Petit titre de section en majuscules (GÉNÉRAL, COMPTE…).
class TitreSection extends StatelessWidget {
  const TitreSection(this.texte, {super.key});
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 10),
      child: Text(
        texte.toUpperCase(),
        style: const TextStyle(
          color: CargoColors.text2,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.6,
        ),
      ),
    );
  }
}

/// Carte en verre qui regroupe des [LigneReglage], séparées par un trait fin.
class GroupeReglages extends StatelessWidget {
  const GroupeReglages({super.key, required this.lignes});
  final List<Widget> lignes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: VerreLiquide(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (var i = 0; i < lignes.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: VerreCouleurs.separateur,
                  ),
                lignes[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Une ligne de réglage : icône, titre, puis une valeur et › (ou [fin], ex. un interrupteur).
class LigneReglage extends StatelessWidget {
  const LigneReglage({
    super.key,
    required this.icone,
    required this.titre,
    this.valeur,
    this.fin,
    this.onTap,
    this.couleurIcone = CargoColors.text2,
    this.couleurTitre,
  });

  final IconData icone;
  final String titre;
  final String? valeur;
  final Widget? fin;
  final VoidCallback? onTap;
  final Color couleurIcone;

  /// Ex. rouge pour « Supprimer le compte ». Par défaut : couleur du thème.
  final Color? couleurTitre;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 56,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      leading: Icon(icone, color: couleurIcone),
      title: Text(titre, style: TextStyle(fontSize: 16, color: couleurTitre)),
      trailing:
          fin ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (valeur != null)
                Text(
                  valeur!,
                  style: const TextStyle(
                    color: CargoColors.text2,
                    fontSize: 15,
                  ),
                ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: CargoColors.muted,
                ),
              ],
            ],
          ),
      onTap: onTap,
    );
  }
}
