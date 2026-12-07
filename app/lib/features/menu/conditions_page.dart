// Responsable : Dev C (Hedi & Youssef) — « Conditions d'utilisation »
// (Paramètres › À propos, et page À propos de CarGo).
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/verre_liquide.dart';
import 'menu_widgets.dart';

class ConditionsPage extends StatelessWidget {
  const ConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final articles = [
      (
        tr('Le service'),
        tr(
          "CarGo met en relation des conducteurs et des passagers qui font le même trajet, pour partager les frais de route. CarGo n'est pas une entreprise de transport : chaque trajet est un accord entre le conducteur et ses passagers.",
        ),
      ),
      (
        tr('Votre compte'),
        tr(
          'Vous devez avoir au moins 18 ans et donner des informations exactes (nom, numéro de téléphone). Votre compte est personnel : ne partagez pas votre mot de passe.',
        ),
      ),
      (
        tr("Vérification d'identité"),
        tr(
          "Pour la sécurité de tous, CarGo peut vous demander votre carte d'identité (CIN), et votre permis de conduire si vous publiez des trajets. Ces documents servent uniquement à vérifier votre identité.",
        ),
      ),
      (
        tr('Règles pour les conducteurs'),
        tr(
          "Ayez un permis valide et une voiture assurée, en bon état. Respectez le code de la route et l'heure de départ annoncée. Le prix sert à partager les frais du trajet, pas à faire du bénéfice.",
        ),
      ),
      (
        tr('Règles pour les passagers'),
        tr(
          "Soyez à l'heure au point de départ et respectez le conducteur, les autres passagers et la voiture. Si vous ne pouvez plus venir, annulez votre demande le plus tôt possible.",
        ),
      ),
      (
        tr('Paiement'),
        tr(
          'Le prix est fixé par le conducteur quand il publie le trajet. Vous payez en espèces ou par carte, selon le choix fait dans votre demande.',
        ),
      ),
      (
        tr('Avis et respect'),
        tr(
          'Les avis doivent être honnêtes et polis. Les insultes, les fausses informations et tout comportement dangereux peuvent entraîner la suspension du compte.',
        ),
      ),
      (
        tr('Vos données personnelles'),
        tr(
          'CarGo utilise vos informations (nom, numéro, trajets, avis) seulement pour faire fonctionner le service. Elles ne sont jamais vendues, et vous pouvez demander leur suppression.',
        ),
      ),
      (
        tr('Responsabilité'),
        tr(
          "CarGo est un projet étudiant. Chaque utilisateur est responsable de son comportement pendant le trajet. CarGo ne peut pas être tenu responsable d'un retard, d'une annulation ou d'un incident sur la route.",
        ),
      ),
      (
        tr('Modifications'),
        tr(
          'Ces conditions peuvent changer. En continuant à utiliser CarGo, vous acceptez la dernière version.',
        ),
      ),
    ];

    return PageMenu(
      titre: tr("Conditions d'utilisation"),
      enfants: [
        Text(
          tr('Dernière mise à jour : 7 décembre 2026'),
          style: const TextStyle(color: CargoColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 16),
        for (final (i, (titre, texte)) in articles.indexed) ...[
          _Article(
            key: ValueKey('article-${i + 1}'),
            numero: i + 1,
            titre: titre,
            texte: texte,
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        Center(
          child: Text(
            tr('En utilisant CarGo, vous acceptez ces conditions.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: CargoColors.go,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Un article : numéro dans une pastille verte, titre, puis le texte.
class _Article extends StatelessWidget {
  const _Article({
    super.key,
    required this.numero,
    required this.titre,
    required this.texte,
  });

  final int numero;
  final String titre;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return VerreLiquide(
      borderRadius: const BorderRadius.all(Radius.circular(22)),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CargoColors.go.withValues(alpha: 0.16),
            ),
            child: Text(
              '$numero',
              style: const TextStyle(
                color: CargoColors.go,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  texte,
                  style: const TextStyle(
                    color: CargoColors.text2,
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
