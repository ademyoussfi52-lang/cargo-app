// Responsable : Dev C (Hedi & Youssef) — « Comment utiliser CarGo » (menu ☰).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/verre_liquide.dart';
import 'menu_widgets.dart';

class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  bool _conducteur = false;

  @override
  Widget build(BuildContext context) {
    final etapes = _conducteur
        ? [
            (
              tr('Passez en mode Publier'),
              tr("Sur l'Accueil, touchez « Publier »."),
            ),
            (
              tr('Publiez votre trajet'),
              tr(
                "Indiquez le départ, l'arrivée, l'heure, les places et le prix.",
              ),
            ),
            (
              tr('Acceptez les passagers'),
              tr("Dans l'onglet Demandes, acceptez ou refusez chaque demande."),
            ),
            (
              tr('Partez ensemble'),
              tr('Après le trajet, vos passagers vous donnent une note.'),
            ),
          ]
        : [
            (
              tr('Choisissez votre trajet'),
              tr("Sur l'Accueil, indiquez le départ, l'arrivée et l'heure."),
            ),
            (
              tr('Comparez les offres'),
              tr("Regardez le prix, l'heure et la note de chaque conducteur."),
            ),
            (
              tr('Réservez et payez'),
              tr('Envoyez une demande, puis choisissez espèces ou carte.'),
            ),
            (
              tr('Notez votre conducteur'),
              tr('Après le trajet, donnez des étoiles et un commentaire.'),
            ),
          ];

    return PageMenu(
      titre: tr('Comment utiliser CarGo'),
      enfants: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(tr('Passager'))),
            ButtonSegment(value: true, label: Text(tr('Conducteur'))),
          ],
          selected: {_conducteur},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _conducteur = s.first),
        ),
        const SizedBox(height: 20),
        for (final (i, (titre, texte)) in etapes.indexed) ...[
          _Etape(numero: i + 1, titre: titre, texte: texte),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        VerreLiquide(
          couleurBord: CargoColors.go.withValues(alpha: 0.4),
          borderRadius: const BorderRadius.all(Radius.circular(22)),
          child: Material(
            type: MaterialType.transparency,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              leading: const Icon(
                Icons.help_outline_rounded,
                color: CargoColors.go,
              ),
              title: Text(
                tr('Une question ?'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                tr("Voir l'aide et les questions fréquentes"),
                style: const TextStyle(color: CargoColors.text2),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: CargoColors.muted,
              ),
              onTap: () => context.push(Routes.aide),
            ),
          ),
        ),
      ],
    );
  }
}

/// Une étape numérotée (rond vert, titre, explication).
class _Etape extends StatelessWidget {
  const _Etape({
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
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 18,
              backgroundColor: CargoColors.go,
              child: Text(
                '$numero',
                style: const TextStyle(
                  color: CargoColors.goDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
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
                const SizedBox(height: 4),
                Text(
                  texte,
                  style: const TextStyle(
                    color: CargoColors.text2,
                    fontSize: 14,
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
