// Composants réutilisables (boutons, champs, carte d'offre, placeholder d'écran).
// FICHIER PARTAGÉ — modifications via une PR dédiée.
import 'package:flutter/material.dart';

import '../i18n/langue.dart';
import '../../models/trajet.dart';
import '../theme/app_theme.dart';

/// Bouton principal vert (ou contour si [outlined]).
class CargoButton extends StatelessWidget {
  const CargoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.outlined = false,
    this.danger = false,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool danger;

  /// Affiche un indicateur de chargement et désactive le bouton.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    const size = Size.fromHeight(56);
    if (loading) {
      return FilledButton(
        onPressed: null,
        style: FilledButton.styleFrom(
          minimumSize: size,
          shape: shape,
          disabledBackgroundColor: CargoColors.go.withValues(alpha: 0.55),
        ),
        child: Semantics(
          label: tr('Chargement'),
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: CargoColors.goDark,
            ),
          ),
        ),
      );
    }
    if (outlined || danger) {
      final c = danger ? CargoColors.danger : CargoColors.text;
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          shape: shape,
          foregroundColor: c,
          side: BorderSide(
            color: danger ? CargoColors.danger : CargoColors.line,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      );
    }
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: size,
        shape: shape,
        backgroundColor: CargoColors.go,
        foregroundColor: CargoColors.goDark,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Carte d'offre (nom, note, heure, places, prix, trajet).
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.trajet,
    this.isMine = false,
    this.onTap,
  });
  final Trajet trajet;
  final bool isMine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final heure = TimeOfDay.fromDateTime(trajet.dateHeure).format(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: CargoColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isMine ? CargoColors.go : CargoColors.line,
            width: isMine ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: CargoColors.go,
                  child: Text(
                    trajet.conducteurInitiales,
                    style: const TextStyle(
                      color: CargoColors.goDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMine ? tr('Votre offre') : trajet.conducteurNom,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        tr('★ {note} · {n} avis', {
                          'note': trajet.conducteurNote.toStringAsFixed(1),
                          'n': trajet.conducteurNbAvis,
                        }),
                        style: const TextStyle(
                          color: CargoColors.go,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(heure, style: CargoTheme.display(17)),
                    Text(
                      tr('{places} places · {prix} DT', {
                        'places': trajet.placesLibres,
                        'prix': trajet.prixParPlace.toStringAsFixed(0),
                      }),
                      style: const TextStyle(
                        color: CargoColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${trajet.depart.adresse} → ${trajet.arrivee.adresse}',
              style: const TextStyle(color: CargoColors.text2),
            ),
          ],
        ),
      ),
    );
  }
}

/// Écran « à construire » : sert de point de départ à chaque développeur.
class ScreenPlaceholder extends StatelessWidget {
  const ScreenPlaceholder({
    super.key,
    required this.title,
    required this.owner,
    this.notes = '',
  });
  final String title;
  final String owner;
  final String notes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: CargoColors.bg),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: CargoTheme.display(22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                tr('À développer par : {dev}', {'dev': owner}),
                style: const TextStyle(color: CargoColors.go),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  notes,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: CargoColors.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
