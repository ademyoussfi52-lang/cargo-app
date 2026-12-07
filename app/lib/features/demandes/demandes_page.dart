// Responsable : Dev C (Hedi & Youssef)
// Écran « Demandes » (conducteur) : demandes reçues → Accepter / Refuser. Maquette : request.
import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/models.dart';
import 'demande_recue.dart';
import 'format.dart';
import 'serveur_demandes.dart';
import '../../core/widgets/verre_liquide.dart';
import '../menu/menu_lateral.dart';

class DemandesPage extends StatefulWidget {
  const DemandesPage({
    super.key,
    this.charger = demandesServeur,
    this.repondre = reponseServeur,
    this.actualisation = const Duration(seconds: 20),
  });

  /// Charge les demandes reçues (serveur ; remplacé dans les tests).
  final ChargeurDemandes charger;

  /// Accepte ou refuse une demande (serveur ; remplacé dans les tests).
  final RepondeurDemande repondre;

  /// Recharge les demandes à cet intervalle : une nouvelle demande apparaît
  /// sans que le conducteur ait à tirer la liste vers le bas.
  final Duration actualisation;

  @override
  State<DemandesPage> createState() => _DemandesPageState();
}

class _DemandesPageState extends State<DemandesPage> {
  /// null tant que le premier chargement n'est pas fini.
  List<DemandeRecue>? _demandes;
  Object? _erreur;

  /// Demandes dont la réponse part au serveur (boutons désactivés).
  final _enCours = <String>{};

  Timer? _minuteur;

  @override
  void initState() {
    super.initState();
    _charger();
    _minuteur = Timer.periodic(widget.actualisation, (_) => _charger());
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    super.dispose();
  }

  Future<void> _charger() async {
    try {
      final demandes = await widget.charger();
      if (mounted) {
        setState(() {
          _demandes = demandes;
          _erreur = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _erreur = e);
    }
  }

  void _reessayer() {
    setState(() {
      _erreur = null;
      _demandes = null;
    });
    _charger();
  }

  Future<void> _repondre(DemandeRecue d, {required bool accepter}) async {
    final id = d.demande.id;
    if (!_enCours.add(id)) return; // double appui
    setState(() {});
    final messenger = ScaffoldMessenger.of(context);
    final nom = d.demande.passagerNom;
    try {
      await widget.repondre(id, accepter: accepter);
      if (!mounted) return;
      setState(() {
        _demandes = [
          for (final x in _demandes ?? const <DemandeRecue>[])
            x.demande.id == id
                ? x.avecStatut(
                    accepter ? StatutDemande.acceptee : StatutDemande.refusee,
                  )
                : x,
        ];
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            accepter
                ? tr('Place réservée pour {nom}. Il est prévenu.', {'nom': nom})
                : tr('Demande de {nom} refusée.', {'nom': nom}),
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageErreurDemandes(e))));
    } finally {
      if (mounted) setState(() => _enCours.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final demandes = _demandes;
    final aTraiter =
        demandes?.any((d) => d.demande.statut == StatutDemande.enAttente) ??
        false;
    return Scaffold(
      body: SafeArea(
        bottom: false, // la liste passe sous la barre du bas
        child: RefreshIndicator(
          color: CargoColors.go,
          onRefresh: _charger,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              32 + MediaQuery.paddingOf(context).bottom, // place de la barre
            ),
            children: [
              Row(
                children: [
                  const BoutonMenu(),
                  Expanded(
                    child: Text(tr('Demandes'), style: CargoTheme.display(30)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_erreur != null && demandes == null)
                _ErreurDemandes(
                  message: messageErreurDemandes(_erreur!),
                  onReessayer: _reessayer,
                )
              else if (demandes == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(
                      key: Key('chargement-demandes'),
                      color: CargoColors.go,
                    ),
                  ),
                )
              else if (demandes.isEmpty)
                const _AucuneDemande()
              else
                for (final d in demandes) ...[
                  _CarteDemande(
                    demande: d,
                    occupe: _enCours.contains(d.demande.id),
                    onAccepter: () => _repondre(d, accepter: true),
                    onRefuser: () => _repondre(d, accepter: false),
                  ),
                  const SizedBox(height: 16),
                ],
              if (aTraiter)
                Text(
                  tr(
                    'Si vous acceptez, la place est réservée et le passager est prévenu.',
                  ),
                  style: TextStyle(color: CargoColors.muted, fontSize: 15),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le serveur n'a pas répondu : message et bouton « Réessayer ».
class _ErreurDemandes extends StatelessWidget {
  const _ErreurDemandes({required this.message, required this.onReessayer});
  final String message;
  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.cloud_off, color: CargoColors.muted, size: 48),
          const SizedBox(height: 12),
          Text(tr('Demandes indisponibles'), style: CargoTheme.display(16)),
          const SizedBox(height: 8),
          Text(
            message,
            key: const Key('erreur-demandes'),
            textAlign: TextAlign.center,
            style: TextStyle(color: CargoColors.muted),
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

class _CarteDemande extends StatelessWidget {
  const _CarteDemande({
    required this.demande,
    required this.onAccepter,
    required this.onRefuser,
    this.occupe = false,
  });
  final DemandeRecue demande;

  /// La réponse part au serveur : boutons désactivés.
  final bool occupe;
  final VoidCallback onAccepter;
  final VoidCallback onRefuser;

  @override
  Widget build(BuildContext context) {
    final d = demande.demande;
    final t = demande.trajet;
    final enAttente = d.statut == StatutDemande.enAttente;
    // Carte en verre ; bord vert tant que la demande attend une réponse.
    return VerreLiquide(
      padding: const EdgeInsets.all(20),
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      couleurBord: enAttente ? CargoColors.go : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Entete(statut: d.statut, date: d.date),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: CargoColors.go,
                child: Text(
                  initiales(d.passagerNom),
                  style: CargoTheme.display(20, color: CargoColors.goDark),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.passagerNom,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      tr('Passager'),
                      style: TextStyle(color: CargoColors.muted, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: CargoColors.verreChamp,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CargoColors.verreBord),
            ),
            child: Column(
              children: [
                _Ligne(
                  tr('Trajet'),
                  '${t.depart.adresse} → ${t.arrivee.adresse}',
                ),
                _Ligne(tr('Heure'), heure(t.dateHeure)),
                _Ligne(tr('Paiement'), libellePaiement(d.modePaiement)),
              ],
            ),
          ),
          if (enAttente) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CargoButton(
                    label: tr('Refuser'),
                    danger: true,
                    onPressed: occupe ? null : onRefuser,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CargoButton(
                    label: tr('Accepter'),
                    loading: occupe,
                    onPressed: onAccepter,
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

/// « ● NOUVELLE DEMANDE · À L'INSTANT » ou « ACCEPTÉE · IL Y A 3 H ».
class _Entete extends StatelessWidget {
  const _Entete({required this.statut, required this.date});
  final StatutDemande statut;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final (libelle, couleur) = switch (statut) {
      StatutDemande.enAttente => (tr('Nouvelle demande'), CargoColors.go),
      StatutDemande.acceptee => (tr('Acceptée'), CargoColors.go),
      StatutDemande.refusee => (tr('Refusée'), CargoColors.danger),
    };
    return Row(
      children: [
        Icon(
          statut == StatutDemande.enAttente
              ? Icons.circle
              : statut == StatutDemande.acceptee
              ? Icons.check_circle
              : Icons.cancel,
          size: 12,
          color: couleur,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '$libelle · ${depuis(date)}'.toUpperCase(),
            style: TextStyle(
              color: couleur,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne(this.libelle, this.valeur);
  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            libelle,
            style: const TextStyle(color: CargoColors.muted, fontSize: 15),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              valeur,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _AucuneDemande extends StatelessWidget {
  const _AucuneDemande();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: CargoColors.muted),
          SizedBox(height: 12),
          Text(
            tr('Aucune demande pour le moment'),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4),
          Text(
            tr('Les passagers intéressés par vos trajets apparaîtront ici.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: CargoColors.muted),
          ),
        ],
      ),
    );
  }
}
