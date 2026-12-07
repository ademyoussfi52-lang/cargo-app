// Responsable : Dev C (Hedi & Youssef) — « Aide et questions » (menu ☰).
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/verre_liquide.dart';
import 'menu_widgets.dart';

class AidePage extends StatelessWidget {
  const AidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final questions = [
      (
        tr('Comment réserver un trajet ?'),
        tr(
          "Sur l'Accueil, choisissez « Chercher » et indiquez votre trajet. Choisissez ensuite une offre et envoyez une demande au conducteur.",
        ),
      ),
      (
        tr('Comment payer mon trajet ?'),
        tr('En envoyant votre demande, choisissez « Espèces » ou « Carte ».'),
      ),
      (
        tr('Comment proposer un trajet ?'),
        tr(
          "Sur l'Accueil, choisissez « Publier », puis indiquez le départ, l'arrivée, l'heure, les places et le prix.",
        ),
      ),
      (
        tr('Pourquoi vérifier mon identité ?'),
        tr(
          "Pour la sécurité de tous : envoyez votre carte d'identité, et votre permis si vous conduisez. Ouvrez Paramètres › Vérifier mon identité.",
        ),
      ),
      (
        tr('Comment noter un conducteur ?'),
        tr(
          'Après le trajet, donnez de 1 à 5 étoiles et, si vous voulez, un commentaire.',
        ),
      ),
      (
        tr('Comment changer la langue ?'),
        tr('Ouvrez Paramètres › Langue et choisissez votre langue.'),
      ),
      (
        tr("J'ai oublié mon mot de passe"),
        tr(
          "Sur l'écran de connexion, touchez « Mot de passe oublié ? » : vous recevrez un lien par e-mail.",
        ),
      ),
    ];

    return PageMenu(
      titre: tr('Aide et questions'),
      enfants: [
        for (final (question, reponse) in questions) ...[
          VerreLiquide(
            borderRadius: const BorderRadius.all(Radius.circular(22)),
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                shape: const RoundedRectangleBorder(),
                collapsedShape: const RoundedRectangleBorder(),
                iconColor: CargoColors.go,
                collapsedIconColor: CargoColors.muted,
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedAlignment: Alignment.centerLeft,
                title: Text(
                  question,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  Text(
                    reponse,
                    style: const TextStyle(
                      color: CargoColors.text2,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
