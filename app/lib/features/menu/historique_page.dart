// Responsable : Dev C (Hedi & Youssef) — page « Historique » (menu ☰) :
// onglet Passager (mes demandes, même refusées) et onglet Conducteur (mes trajets
// avec leurs passagers).
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../core/widgets/verre_liquide.dart';
import '../../models/models.dart';
import '../demandes/format.dart';
import '../demandes/serveur_demandes.dart' show messageErreurDemandes;
import 'historique.dart';
import 'menu_widgets.dart';

class HistoriquePage extends StatefulWidget {
  const HistoriquePage({
    super.key,
    this.chargeur = historiqueServeur,
    this.maintenant,
  });

  /// Lit l'historique (remplacé par un faux dans les tests).
  final ChargeurHistorique chargeur;

  /// Heure de référence (« Aujourd'hui », « À venir ») ; maintenant par défaut.
  final DateTime? maintenant;

  @override
  State<HistoriquePage> createState() => _HistoriquePageState();
}

class _HistoriquePageState extends State<HistoriquePage> {
  Historique? _historique;
  Object? _erreur;
  bool _conducteur = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _erreur = null);
    try {
      final h = await widget.chargeur();
      if (mounted) setState(() => _historique = h);
    } catch (e) {
      if (mounted) setState(() => _erreur = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maintenant = widget.maintenant ?? DateTime.now();
    final h = _historique;
    return PageMenu(
      titre: tr('Historique'),
      enfants: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.airline_seat_recline_normal_rounded),
              label: Text(tr('Passager')),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.directions_car_rounded),
              label: Text(tr('Conducteur')),
            ),
          ],
          selected: {_conducteur},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _conducteur = s.first),
        ),
        const SizedBox(height: 20),
        if (_erreur != null)
          _Erreur(
            message: messageErreurDemandes(_erreur!),
            onReessayer: _charger,
          )
        else if (h == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: CircularProgressIndicator(color: CargoColors.go),
            ),
          )
        else if (!_conducteur)
          if (h.commePassager.isEmpty)
            _Vide(
              icone: Icons.airline_seat_recline_normal_rounded,
              titre: tr('Aucun trajet comme passager'),
              texte: tr(
                'Vos demandes de trajet, acceptées ou refusées, apparaîtront ici.',
              ),
            )
          else
            for (final (demande, trajet) in h.commePassager) ...[
              _CarteDemande(
                demande: demande,
                trajet: trajet,
                maintenant: maintenant,
              ),
              const SizedBox(height: 14),
            ]
        else if (h.commeConducteur.isEmpty)
          _Vide(
            icone: Icons.directions_car_rounded,
            titre: tr('Aucun trajet comme conducteur'),
            texte: tr(
              'Les trajets que vous publiez apparaîtront ici, avec vos passagers.',
            ),
          )
        else
          for (final conduit in h.commeConducteur) ...[
            _CarteTrajet(conduit: conduit, maintenant: maintenant),
            const SizedBox(height: 14),
          ],
      ],
    );
  }
}

/// Une de mes demandes comme passager (statut, trajet, conducteur, prix, paiement).
class _CarteDemande extends StatelessWidget {
  const _CarteDemande({
    required this.demande,
    required this.trajet,
    required this.maintenant,
  });

  final Demande demande;
  final Trajet trajet;
  final DateTime maintenant;

  @override
  Widget build(BuildContext context) {
    final (libelle, couleur, icone) = switch (demande.statut) {
      StatutDemande.acceptee => (
        tr('Acceptée'),
        CargoColors.go,
        Icons.check_circle,
      ),
      StatutDemande.refusee => (
        tr('Refusée'),
        CargoColors.danger,
        Icons.cancel,
      ),
      StatutDemande.enAttente => (
        tr('En attente'),
        CargoColors.text2,
        Icons.schedule_rounded,
      ),
    };
    return VerreLiquide(
      padding: const EdgeInsets.all(18),
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      couleurBord: demande.statut == StatutDemande.refusee
          ? CargoColors.danger.withValues(alpha: 0.5)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Entete(
            libelle: libelle,
            couleur: couleur,
            icone: icone,
            date: jourEtHeure(trajet.dateHeure, maintenant: maintenant),
          ),
          const SizedBox(height: 14),
          _Itineraire(trajet: trajet),
          const SizedBox(height: 14),
          _Details(
            lignes: [
              (tr('Conducteur'), trajet.conducteurNom),
              (
                tr('Prix'),
                tr('{prix} DT / place', {
                  'prix': prixTexte(trajet.prixParPlace),
                }),
              ),
              (tr('Paiement'), libellePaiement(demande.modePaiement)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Un de mes trajets comme conducteur, avec ses passagers.
class _CarteTrajet extends StatelessWidget {
  const _CarteTrajet({required this.conduit, required this.maintenant});

  final TrajetConduit conduit;
  final DateTime maintenant;

  @override
  Widget build(BuildContext context) {
    final t = conduit.trajet;
    final passagers = conduit.passagers;
    final termine =
        t.statut == StatutTrajet.termine || t.dateHeure.isBefore(maintenant);
    return VerreLiquide(
      padding: const EdgeInsets.all(18),
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      couleurBord: termine ? null : CargoColors.go.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Entete(
            libelle: termine ? tr('Terminé') : tr('À venir'),
            couleur: termine ? CargoColors.text2 : CargoColors.go,
            icone: termine ? Icons.flag_rounded : Icons.upcoming_rounded,
            date: jourEtHeure(t.dateHeure, maintenant: maintenant),
          ),
          const SizedBox(height: 14),
          _Itineraire(trajet: t),
          const SizedBox(height: 14),
          _Details(
            lignes: [
              (
                tr('Prix'),
                tr('{prix} DT / place', {'prix': prixTexte(t.prixParPlace)}),
              ),
              (
                tr('Passagers'),
                switch (passagers.length) {
                  0 => tr('Aucun passager'),
                  1 => tr('1 passager'),
                  final n => tr('{n} passagers', {'n': n}),
                },
              ),
            ],
          ),
          for (final p in passagers) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: CargoColors.go,
                  child: Text(
                    initiales(p.nom),
                    style: CargoTheme.display(13, color: CargoColors.goDark),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    p.nom,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  libellePaiement(p.modePaiement),
                  style: const TextStyle(
                    color: CargoColors.muted,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// « ✓ ACCEPTÉE ……… Demain · 18:00 ».
class _Entete extends StatelessWidget {
  const _Entete({
    required this.libelle,
    required this.couleur,
    required this.icone,
    required this.date,
  });

  final String libelle;
  final Color couleur;
  final IconData icone;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, size: 16, color: couleur),
        const SizedBox(width: 8),
        Text(
          libelle.toUpperCase(),
          style: TextStyle(
            color: couleur,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            date,
            textAlign: TextAlign.end,
            style: const TextStyle(color: CargoColors.text2, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

/// Départ (point vert) → arrivée (repère bleu).
class _Itineraire extends StatelessWidget {
  const _Itineraire({required this.trajet});

  final Trajet trajet;

  @override
  Widget build(BuildContext context) {
    Widget ligne(IconData icone, Color couleur, String lieu) => Row(
      children: [
        Icon(icone, size: 18, color: couleur),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            lieu,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
    return Column(
      children: [
        ligne(Icons.trip_origin_rounded, CargoColors.go, trajet.depart.adresse),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: 2,
              height: 14,
              color: CargoColors.verreBord,
            ),
          ),
        ),
        ligne(Icons.place_rounded, CargoColors.blue, trajet.arrivee.adresse),
      ],
    );
  }
}

/// Encadré « libellé ……… valeur ».
class _Details extends StatelessWidget {
  const _Details({required this.lignes});

  final List<(String, String)> lignes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: CargoColors.verreChamp,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CargoColors.verreBord),
      ),
      child: Column(
        children: [
          for (final (libelle, valeur) in lignes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Text(
                    libelle,
                    style: const TextStyle(
                      color: CargoColors.muted,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      valeur,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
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

class _Vide extends StatelessWidget {
  const _Vide({required this.icone, required this.titre, required this.texte});

  final IconData icone;
  final String titre;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(icone, size: 48, color: CargoColors.muted),
          const SizedBox(height: 12),
          Text(
            titre,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            texte,
            textAlign: TextAlign.center,
            style: const TextStyle(color: CargoColors.muted),
          ),
        ],
      ),
    );
  }
}

class _Erreur extends StatelessWidget {
  const _Erreur({required this.message, required this.onReessayer});

  final String message;
  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(Icons.cloud_off, color: CargoColors.muted, size: 48),
          const SizedBox(height: 12),
          Text(tr('Historique indisponible'), style: CargoTheme.display(16)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: CargoColors.muted),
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
