// Responsable : Dev C (Hedi & Youssef)
// Fenêtre « Mode de paiement » ouverte quand le passager choisit une offre.
// Contrat avec Dev B : la page Offres appelle simplement showModePaiementSheet(context, trajet).
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/models.dart';
import 'format.dart';

/// Ouvre la feuille et renvoie le mode choisi (null si le passager ferme la feuille).
Future<ModePaiement?> showModePaiementSheet(
  BuildContext context,
  Trajet trajet,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final mode = await showModalBottomSheet<ModePaiement>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: CargoColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => ModePaiementSheet(trajet: trajet),
  );
  if (mode != null) {
    // TODO(Dev C, étape 3 #20): Backend.instance.creerDemande(trajet.id, mode) + gestion des erreurs.
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          tr('Demande envoyée à {nom} ({mode}).', {
            'nom': trajet.conducteurNom,
            'mode': libellePaiement(mode),
          }),
        ),
      ),
    );
  }
  return mode;
}

class ModePaiementSheet extends StatefulWidget {
  const ModePaiementSheet({super.key, required this.trajet});
  final Trajet trajet;

  @override
  State<ModePaiementSheet> createState() => _ModePaiementSheetState();
}

class _ModePaiementSheetState extends State<ModePaiementSheet> {
  ModePaiement _mode = ModePaiement.especes;

  @override
  Widget build(BuildContext context) {
    final t = widget.trajet;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('Mode de paiement'), style: CargoTheme.display(24)),
            const SizedBox(height: 10),
            Text(
              '${t.conducteurNom} · ${heure(t.dateHeure)} · ${t.depart.adresse} → ${t.arrivee.adresse}',
              style: const TextStyle(color: CargoColors.text2, fontSize: 15),
            ),
            const SizedBox(height: 20),
            _OptionPaiement(
              icone: Icons.payments_outlined,
              titre: tr('Espèces'),
              sousTitre: tr('Payer le conducteur à bord'),
              choisi: _mode == ModePaiement.especes,
              onTap: () => setState(() => _mode = ModePaiement.especes),
            ),
            const SizedBox(height: 12),
            _OptionPaiement(
              icone: Icons.credit_card,
              titre: tr('Carte bancaire'),
              sousTitre: tr("Paiement sécurisé dans l'appli"),
              choisi: _mode == ModePaiement.carte,
              onTap: () => setState(() => _mode = ModePaiement.carte),
            ),
            const SizedBox(height: 20),
            CargoButton(
              label: tr('Envoyer la demande'),
              onPressed: () => Navigator.pop(context, _mode),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionPaiement extends StatelessWidget {
  const _OptionPaiement({
    required this.icone,
    required this.titre,
    required this.sousTitre,
    required this.choisi,
    required this.onTap,
  });
  final IconData icone;
  final String titre;
  final String sousTitre;
  final bool choisi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rayon = BorderRadius.circular(20);
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: choisi,
      child: Material(
        color: choisi
            ? CargoColors.go.withValues(alpha: 0.08)
            : CargoColors.surface2,
        shape: RoundedRectangleBorder(
          borderRadius: rayon,
          side: BorderSide(
            color: choisi ? CargoColors.go : CargoColors.line,
            width: choisi ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: rayon,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Icon(icone, color: CargoColors.go, size: 28),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titre,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sousTitre,
                        style: const TextStyle(
                          color: CargoColors.muted,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                _Pastille(choisi: choisi),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Indicateur rond (style bouton radio) de la maquette.
class _Pastille extends StatelessWidget {
  const _Pastille({required this.choisi});
  final bool choisi;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: choisi ? CargoColors.go : null,
        border: choisi ? null : Border.all(color: CargoColors.muted, width: 2),
      ),
      alignment: Alignment.center,
      child: choisi
          ? Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: CargoColors.goDark,
              ),
            )
          : null,
    );
  }
}
