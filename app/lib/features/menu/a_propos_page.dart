// Responsable : Dev C (Hedi & Youssef) — « À propos de CarGo » (menu ☰).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/symbole_cargo.dart';
import '../../core/widgets/verre_liquide.dart';
import 'menu_widgets.dart';
import 'preferences.dart';

class AProposPage extends StatelessWidget {
  const AProposPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Noms propres : affichés tels quels dans toutes les langues.
    const equipe = [
      'Adem Youssfi',
      'Mohamed Ali Beaoui',
      'Mohamed Hedi Trigui',
      'Youssef Jmail',
    ];
    return PageMenu(
      titre: tr('À propos de CarGo'),
      enfants: [
        const Center(child: SymboleCargo(taille: 72)),
        const SizedBox(height: 12),
        Center(
          child: Text.rich(
            TextSpan(
              text: 'Car',
              children: [
                TextSpan(
                  text: 'Go',
                  style: CargoTheme.display(30, color: CargoColors.go),
                ),
              ],
            ),
            style: CargoTheme.display(30),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            tr('Covoiturez en toute confiance.'),
            style: const TextStyle(color: CargoColors.text2, fontSize: 16),
          ),
        ),
        const SizedBox(height: 24),
        VerreLiquide(
          borderRadius: const BorderRadius.all(Radius.circular(22)),
          padding: const EdgeInsets.all(18),
          child: Text(
            tr(
              "CarGo est une application de covoiturage réalisée par des étudiants de SUP'COM, dans le module Développement d'applications mobiles (2026-2027).",
            ),
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
        ),
        const SizedBox(height: 16),
        TitreSection(tr("L'équipe")),
        GroupeReglages(
          lignes: [
            for (final nom in equipe)
              ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                leading: const Icon(
                  Icons.person_outline_rounded,
                  color: CargoColors.go,
                ),
                title: Text(
                  nom,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        GroupeReglages(
          lignes: [
            LigneReglage(
              key: const Key('lien-conditions'),
              icone: Icons.gavel_rounded,
              titre: tr("Conditions d'utilisation"),
              onTap: () => context.push(Routes.conditions),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            tr('Version {v}', {'v': versionCargo}),
            style: const TextStyle(color: CargoColors.muted, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
