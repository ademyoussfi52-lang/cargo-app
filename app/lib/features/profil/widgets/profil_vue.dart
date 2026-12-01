// Responsable : Dev A (Adem)
// Contenu commun aux écrans « Mon profil » et « Profil conducteur » (maquette semaine 3).
import 'package:flutter/material.dart';

import '../../../core/i18n/langue.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cargo_widgets.dart';
import '../profil_public.dart';
import '../../../core/widgets/verre_liquide.dart';

/// Charge un profil et gère les états chargement / erreur / contenu.
class ProfilChargeur extends StatefulWidget {
  const ProfilChargeur({
    super.key,
    required this.charger,
    required this.id,
    required this.builder,
  });

  final ChargerProfil charger;
  final String? id;
  final Widget Function(BuildContext, ProfilPublic) builder;

  @override
  State<ProfilChargeur> createState() => _ProfilChargeurState();
}

class _ProfilChargeurState extends State<ProfilChargeur> {
  late Future<ProfilPublic> _futur = widget.charger(widget.id);

  void _recharger() {
    setState(() {
      _futur = widget.charger(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProfilPublic>(
      future: _futur,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(color: CargoColors.go),
          );
        }
        if (s.hasError || !s.hasData) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 40,
                    color: CargoColors.muted,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      'Le profil n\'a pas pu être chargé. Vérifiez votre connexion.',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: CargoColors.text2,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 200,
                    child: CargoButton(
                      label: tr('Réessayer'),
                      outlined: true,
                      onPressed: _recharger,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          color: CargoColors.go,
          onRefresh: () async => _recharger(),
          child: widget.builder(context, s.data!),
        );
      },
    );
  }
}

/// Page défilante : en-tête, chiffres clés, avis reçus, puis [actions] éventuelles.
class ProfilVue extends StatelessWidget {
  const ProfilVue({super.key, required this.profil, this.actions = const []});

  final ProfilPublic profil;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = profil;
    final depuis = p.nbTrajets > 0
        ? tr('Conducteur depuis {annee}', {'annee': p.membreDepuis.year})
        : tr('Membre depuis {annee}', {'annee': p.membreDepuis.year});
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        32 + MediaQuery.paddingOf(context).bottom, // place de la barre du bas
      ),
      children: [
        // En-tête
        Center(
          child: Semantics(
            label: tr('Photo de profil de {nom}', {'nom': p.nomComplet}),
            // Anneau de verre clair autour de l'avatar.
            child: VerreLiquide(
              teinte: TeinteVerre.clair,
              padding: const EdgeInsets.all(8),
              borderRadius: const BorderRadius.all(Radius.circular(999)),
              child: CircleAvatar(
                radius: 64,
                backgroundColor: CargoColors.go,
                child: Text(
                  p.initiales,
                  style: CargoTheme.display(44, color: CargoColors.goDark),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          p.nomComplet,
          textAlign: TextAlign.center,
          style: CargoTheme.display(28),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            Text(
              depuis,
              style: const TextStyle(color: CargoColors.text2, fontSize: 16),
            ),
            if (p.estVerifie) const _BadgeVerifie(),
          ],
        ),
        const SizedBox(height: 28),

        // Chiffres clés : la note est l'élément mis en avant.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Chiffre(
                  valeur: p.noteTexte,
                  libelle: tr('Note moyenne'),
                  accent: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Chiffre(valeur: '${p.nbAvis}', libelle: tr('Avis')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Chiffre(
                  valeur: '${p.nbTrajets}',
                  libelle: tr('Trajets'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Avis reçus
        Text(tr('Avis reçus'), style: CargoTheme.display(18)),
        const SizedBox(height: 14),
        if (p.avis.isEmpty)
          VerreLiquide(
            padding: const EdgeInsets.all(20),
            borderRadius: const BorderRadius.all(Radius.circular(22)),
            child: Text(
              tr(
                'Pas encore d\'avis. Les passagers peuvent noter un trajet une fois arrivés.',
              ),
              style: TextStyle(
                color: CargoColors.text2,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          )
        else
          for (final a in p.avis) ...[
            _CarteAvis(avis: a),
            const SizedBox(height: 12),
          ],

        if (actions.isNotEmpty) ...[const SizedBox(height: 20), ...actions],
      ],
    );
  }
}

class _BadgeVerifie extends StatelessWidget {
  const _BadgeVerifie();

  @override
  Widget build(BuildContext context) {
    // Pastille de verre, texte vert.
    return VerreLiquide(
      ombre: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      borderRadius: const BorderRadius.all(Radius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: 16, color: CargoColors.go),
          SizedBox(width: 6),
          Text(
            tr('Identité vérifiée'),
            style: TextStyle(
              color: CargoColors.go,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chiffre extends StatelessWidget {
  const _Chiffre({
    required this.valeur,
    required this.libelle,
    this.accent = false,
  });
  final String valeur;
  final String libelle;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$libelle : $valeur',
      excludeSemantics: true,
      // Tuile de verre ; la note moyenne garde son bord vert.
      child: VerreLiquide(
        padding: const EdgeInsets.fromLTRB(16, 18, 12, 16),
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        couleurBord: accent ? const Color(0x662FE07A) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                valeur,
                style: CargoTheme.display(
                  accent ? 34 : 28,
                  color: accent ? CargoColors.go : CargoColors.text,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              libelle,
              style: const TextStyle(
                color: CargoColors.text2,
                fontSize: 14,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteAvis extends StatelessWidget {
  const _CarteAvis({required this.avis});
  final AvisRecu avis;

  @override
  Widget build(BuildContext context) {
    return VerreLiquide(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      borderRadius: const BorderRadius.all(Radius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  avis.auteur,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Semantics(
                label: tr('{n} étoiles sur 5', {'n': avis.note}),
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(
                        Icons.star_rounded,
                        size: 20,
                        color: i <= avis.note
                            ? CargoColors.go
                            : CargoColors.verreActif,
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (avis.commentaire.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              avis.commentaire,
              style: const TextStyle(
                color: CargoColors.text2,
                fontSize: 15.5,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
