// Responsable : Dev C (Hedi & Youssef)
// Écran « Demandes » (conducteur) : demandes reçues → Accepter / Refuser. Maquette : request.
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/models.dart';
import 'demande_recue.dart';
import 'donnees_fictives.dart';
import 'format.dart';
import '../../core/widgets/verre_liquide.dart';
import '../menu/menu_lateral.dart';

class DemandesPage extends StatefulWidget {
  const DemandesPage({super.key, this.demandes});

  /// Demandes à afficher (tests). Par défaut : données fictives de l'étape 1.
  final List<DemandeRecue>? demandes;

  @override
  State<DemandesPage> createState() => _DemandesPageState();
}

class _DemandesPageState extends State<DemandesPage> {
  // TODO(Dev C, étape 3 #20): charger Backend.instance.demandesRecues().
  late List<DemandeRecue> _demandes = widget.demandes ?? demandesFictives();

  void _repondre(DemandeRecue d, {required bool accepter}) {
    // TODO(Dev C, étape 3 #20): Backend.instance.accepterDemande / refuserDemande.
    setState(() {
      _demandes = [
        for (final x in _demandes)
          x.demande.id == d.demande.id
              ? x.avecStatut(
                  accepter ? StatutDemande.acceptee : StatutDemande.refusee,
                )
              : x,
      ];
    });
    final nom = d.demande.passagerNom;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          accepter
              ? tr('Place réservée pour {nom}. Il est prévenu.', {'nom': nom})
              : tr('Demande de {nom} refusée.', {'nom': nom}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aTraiter = _demandes.any(
      (d) => d.demande.statut == StatutDemande.enAttente,
    );
    return Scaffold(
      body: SafeArea(
        bottom: false, // la liste passe sous la barre du bas
        child: ListView(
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
            if (_demandes.isEmpty)
              const _AucuneDemande()
            else
              for (final d in _demandes) ...[
                _CarteDemande(
                  demande: d,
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
    );
  }
}

class _CarteDemande extends StatelessWidget {
  const _CarteDemande({
    required this.demande,
    required this.onAccepter,
    required this.onRefuser,
  });
  final DemandeRecue demande;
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
                    onPressed: onRefuser,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CargoButton(
                    label: tr('Accepter'),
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
