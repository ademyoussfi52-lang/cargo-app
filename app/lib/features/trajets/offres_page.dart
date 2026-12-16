// Responsable : Dev B (Mouhamed Ali)
// Écran : Offres de trajet — sélecteur « Toutes » / « Pour mon trajet ».
// Toucher une offre → aperçu du trajet et du conducteur (apercu_offre.dart),
// puis « Demander une place » → fenêtre « Mode de paiement » de Dev C.
// Données du serveur (serveur_trajets.dart) :
// - « Toutes » : listerOffres ;
// - « Pour mon trajet » : rechercherTrajets avec le départ / l'arrivée choisis dans l'Accueil.
// Rechargées après une publication, une nouvelle recherche, ou en tirant la liste vers le bas.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../auth/widgets/logo_cargo.dart';
import '../../models/models.dart';
import 'apercu_offre.dart';
import 'itineraire.dart';
import 'serveur_trajets.dart';
import '../../core/widgets/verre_liquide.dart';
import '../menu/menu_lateral.dart';

class OffresPage extends StatefulWidget {
  const OffresPage({
    super.key,
    this.pourMonTrajet = false,
    this.chargerOffres = offresServeur,
    this.rechercherOffres = rechercheServeur,
    this.afficherCarte = true,
    this.chargerItineraire = itineraireOsrm,
    this.horloge = DateTime.now,
    this.actualisation = const Duration(minutes: 1),
  });
  final bool pourMonTrajet;

  /// Onglet « Toutes ». Injectable pour les tests.
  final ChargeurOffres chargerOffres;

  /// Onglet « Pour mon trajet ». Injectable pour les tests.
  final RechercheurOffres rechercherOffres;

  /// Mini-carte et itinéraire de l'aperçu (désactivables dans les tests).
  final bool afficherCarte;
  final ChargeurItineraire chargerItineraire;

  /// Heure actuelle : les trajets déjà partis sont masqués. Injectable pour les tests.
  final DateTime Function() horloge;

  /// Toutes les [actualisation], la liste est rechargée sans spinner et les
  /// trajets passés disparaissent même si la page reste ouverte.
  final Duration actualisation;

  @override
  State<OffresPage> createState() => _OffresPageState();
}

class _OffresPageState extends State<OffresPage> {
  /// Liste brute du serveur ; l'écran affiche [_visibles].
  List<Trajet> _offres = const [];
  List<Trajet> _visibles = const [];
  bool _chargement = true;
  Timer? _minuterie;
  String? _erreur;

  /// Numéro du dernier chargement : une réponse plus ancienne est ignorée.
  int _demande = 0;

  RechercheTrajet? get _recherche => rechercheCourante.value;

  @override
  void initState() {
    super.initState();
    rechercheCourante.addListener(_rechercheChange);
    offresModifiees.addListener(_charger);
    _charger();
    _minuterie = Timer.periodic(widget.actualisation, (_) => _actualiser());
  }

  /// Masque tout de suite les trajets passés, puis recharge en silence.
  void _actualiser() {
    if (!mounted) return;
    setState(_filtrer);
    if (!_chargement && _erreur == null) _charger(silencieux: true);
  }

  void _filtrer() {
    _visibles = offresVisibles(_offres, maintenant: widget.horloge());
  }

  @override
  void didUpdateWidget(OffresPage ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.pourMonTrajet != widget.pourMonTrajet) _charger();
  }

  @override
  void dispose() {
    _minuterie?.cancel();
    rechercheCourante.removeListener(_rechercheChange);
    offresModifiees.removeListener(_charger);
    super.dispose();
  }

  void _rechercheChange() {
    if (widget.pourMonTrajet) _charger();
  }

  Future<void> _charger({bool silencieux = false}) async {
    final demande = ++_demande;
    final recherche = _recherche;
    if (widget.pourMonTrajet && recherche == null) {
      // Rien cherché depuis l'Accueil : on invite à choisir un trajet.
      setState(() {
        _offres = const [];
        _filtrer();
        _erreur = null;
        _chargement = false;
      });
      return;
    }
    if (!silencieux) {
      setState(() {
        _chargement = true;
        _erreur = null;
      });
    }
    try {
      final offres = widget.pourMonTrajet
          ? await widget.rechercherOffres(recherche!.depart, recherche.arrivee)
          : await widget.chargerOffres();
      if (!mounted || demande != _demande) return;
      setState(() {
        _offres = offres;
        _filtrer();
        _chargement = false;
      });
    } catch (e) {
      // Un rechargement silencieux raté garde la liste déjà affichée.
      if (!mounted || demande != _demande || silencieux) return;
      setState(() {
        _erreur = messageErreurTrajets(e);
        _chargement = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final recherche = _recherche;
    final sansRecherche = widget.pourMonTrajet && recherche == null;
    final pret = !_chargement && _erreur == null && !sansRecherche;

    return Scaffold(
      body: SafeArea(
        bottom: false, // la liste passe sous la barre du bas
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const BoutonMenu(),
                  Expanded(
                    child: Text(
                      tr('Offres de trajet'),
                      style: CargoTheme.display(22),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(tr('Toutes'))),
                  ButtonSegment(
                    value: true,
                    label: Text(tr('Pour mon trajet')),
                  ),
                ],
                selected: {widget.pourMonTrajet},
                showSelectedIcon: false,
                onSelectionChanged: (s) => context.go(
                  s.first ? '${Routes.offres}?filtre=monTrajet' : Routes.offres,
                ),
              ),
              if (recherche != null && widget.pourMonTrajet) ...[
                const SizedBox(height: 12),
                _RechercheResume(recherche: recherche),
              ],
              const SizedBox(height: 12),
              if (pret) ...[
                Text(
                  _visibles.length > 1
                      ? tr('{n} offres', {'n': _visibles.length})
                      : tr('{n} offre', {'n': _visibles.length}),
                  key: const Key('nb-offres'),
                  style: const TextStyle(color: CargoColors.muted),
                ),
                const SizedBox(height: 8),
              ],
              Expanded(child: _contenu(sansRecherche)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contenu(bool sansRecherche) {
    if (sansRecherche) return const _AucuneRecherche();
    if (_chargement) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('chargement-offres'),
          color: CargoColors.go,
        ),
      );
    }
    final erreur = _erreur;
    if (erreur != null) {
      return _ErreurOffres(message: erreur, onReessayer: _charger);
    }
    final margeBas = 24 + MediaQuery.paddingOf(context).bottom;
    return RefreshIndicator(
      color: CargoColors.go,
      onRefresh: _charger,
      child: _visibles.isEmpty
          // Défilable pour pouvoir tirer vers le bas même sans offre.
          ? LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: c.maxHeight,
                  child: _AucuneOffre(pourMonTrajet: widget.pourMonTrajet),
                ),
              ),
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: margeBas),
              itemCount: _visibles.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => Builder(
                builder: (carte) => OfferCard(
                  trajet: _visibles[i],
                  onTap: () {
                    // L'aperçu jaillit du centre de l'offre touchée.
                    final box = carte.findRenderObject() as RenderBox?;
                    showApercuOffre(
                      context,
                      _visibles[i],
                      origine: box?.localToGlobal(box.size.center(Offset.zero)),
                      afficherCarte: widget.afficherCarte,
                      chargerItineraire: widget.chargerItineraire,
                    );
                  },
                ),
              ),
            ),
    );
  }
}

/// Rappel du trajet recherché + lien pour le modifier.
class _RechercheResume extends StatelessWidget {
  const _RechercheResume({required this.recherche});
  final RechercheTrajet recherche;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('resume-recherche'),
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: VerreCouleurs.champ,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VerreCouleurs.bord),
      ),
      child: Row(
        children: [
          const Icon(Icons.route, color: CargoColors.go, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${recherche.depart.adresse} → ${recherche.arrivee.adresse}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: () => context.go(Routes.accueil),
            child: Text(tr('Modifier')),
          ),
        ],
      ),
    );
  }
}

class _AucuneOffre extends StatelessWidget {
  const _AucuneOffre({required this.pourMonTrajet});
  final bool pourMonTrajet;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Le nom « CarGo » de la page de connexion, en discret (comme un filigrane).
          const Opacity(opacity: 0.25, child: LogoCargo(taille: 44)),
          const SizedBox(height: 16),
          Text(
            pourMonTrajet
                ? tr('Aucune offre pour votre trajet')
                : tr('Aucune offre pour le moment'),
            style: CargoTheme.display(16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            tr('Essayez une autre heure ou un autre point de départ.'),
            style: TextStyle(color: CargoColors.muted),
            textAlign: TextAlign.center,
          ),
          if (pourMonTrajet) ...[
            const SizedBox(height: 20),
            CargoButton(
              label: tr('Modifier la recherche'),
              outlined: true,
              onPressed: () => context.go(Routes.accueil),
            ),
          ],
        ],
      ),
    );
  }
}

/// « Pour mon trajet » sans trajet choisi : on renvoie vers l'Accueil.
class _AucuneRecherche extends StatelessWidget {
  const _AucuneRecherche();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.route, color: CargoColors.muted, size: 48),
          const SizedBox(height: 12),
          Text(
            tr('Choisissez votre trajet'),
            style: CargoTheme.display(16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              "Indiquez votre départ et votre arrivée dans l'Accueil pour voir les offres qui vous conviennent.",
            ),
            style: TextStyle(color: CargoColors.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          CargoButton(
            label: tr('Choisir mon trajet'),
            outlined: true,
            onPressed: () => context.go(Routes.accueil),
          ),
        ],
      ),
    );
  }
}

/// Le serveur n'a pas répondu : message et bouton « Réessayer ».
class _ErreurOffres extends StatelessWidget {
  const _ErreurOffres({required this.message, required this.onReessayer});
  final String message;
  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, color: CargoColors.muted, size: 48),
          const SizedBox(height: 12),
          Text(
            tr('Offres indisponibles'),
            style: CargoTheme.display(16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            key: const Key('erreur-offres'),
            style: TextStyle(color: CargoColors.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          CargoButton(
            label: tr('Réessayer'),
            outlined: true,
            onPressed: onReessayer,
          ),
        ],
      ),
    );
  }
}
