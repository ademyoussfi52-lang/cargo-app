// Composants réutilisables (boutons, champs, carte d'offre, placeholder d'écran).
// FICHIER PARTAGÉ — modifications via une PR dédiée.
import 'package:flutter/material.dart';

import '../i18n/langue.dart';
import '../../models/trajet.dart';
import '../theme/app_theme.dart';
import 'verre_liquide.dart';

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

  /// Fond en verre liquide (vert pour le bouton principal), estompé si désactivé.
  static ButtonLayerBuilder _verre(TeinteVerre teinte, {Color? bord}) =>
      (context, states, child) => Opacity(
        opacity: states.contains(WidgetState.disabled) ? 0.5 : 1,
        child: VerreLiquide(
          teinte: teinte,
          couleurBord: bord,
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          child: child ?? const SizedBox.shrink(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const shape = StadiumBorder();
    const size = Size.fromHeight(56);
    if (loading) {
      return FilledButton(
        onPressed: null,
        style: FilledButton.styleFrom(
          minimumSize: size,
          shape: shape,
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          backgroundBuilder: _verre(TeinteVerre.vert),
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
          // Le bord est dessiné par le verre (rouge pour « Se déconnecter »).
          side: BorderSide.none,
          backgroundBuilder: _verre(
            TeinteVerre.sombre,
            bord: danger ? CargoColors.danger.withValues(alpha: 0.55) : null,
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
        backgroundColor: Colors.transparent,
        disabledBackgroundColor: Colors.transparent,
        foregroundColor: CargoColors.goDark,
        disabledForegroundColor: CargoColors.goDark,
        backgroundBuilder: _verre(TeinteVerre.vert),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Prix en dinars sans zéros inutiles : 4 → « 4 », 3.5 → « 3,5 », 2.25 → « 2,25 ».
String prixTexte(double prix) => prix
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'\.?0+$'), '')
    .replaceAll('.', ',');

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
    final placesPrix = {
      'places': trajet.placesLibres,
      'prix': prixTexte(trajet.prixParPlace),
    };
    const rayon = BorderRadius.all(Radius.circular(24));
    // Carte en verre liquide ; « Votre offre » garde son bord vert.
    return VerreLiquide(
      borderRadius: rayon,
      couleurBord: isMine ? CargoColors.go : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: rayon,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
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
                          trajet.placesLibres > 1
                              ? tr('{places} places · {prix} DT', placesPrix)
                              : tr('{places} place · {prix} DT', placesPrix),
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
