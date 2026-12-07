// Responsable : Dev C (Hedi & Youssef)
// Écran « Notez votre trajet » (passager, après un trajet). Maquette : rating.
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/models.dart';
import '../demandes/format.dart';
import '../demandes/serveur_demandes.dart';
import '../../core/widgets/verre_liquide.dart';

/// Libellé affiché sous les étoiles (index = note).
const libellesNote = [
  '',
  'Mauvais',
  'Passable',
  'Bien',
  'Très bien',
  'Excellent',
];

class NotationPage extends StatefulWidget {
  const NotationPage({
    super.key,
    required this.trajetId,
    this.trajet,
    this.charger = trajetServeur,
    this.envoyer = avisServeur,
  });
  final String trajetId;

  /// Trajet à noter s'il est déjà connu ; sinon il est chargé avec [charger].
  final Trajet? trajet;

  /// Charge le trajet [trajetId] (serveur ; remplacé dans les tests).
  final ChargeurTrajet charger;

  /// Envoie l'avis (serveur ; remplacé dans les tests).
  final EnvoyeurAvis envoyer;

  @override
  State<NotationPage> createState() => _NotationPageState();
}

class _NotationPageState extends State<NotationPage> {
  late Trajet? _trajet = widget.trajet;
  Object? _erreurChargement;
  final _commentaire = TextEditingController();
  int _note = 0;
  bool _envoi = false;
  bool _envoye = false;
  String? _erreurEnvoi;

  @override
  void initState() {
    super.initState();
    if (_trajet == null) _chargerTrajet();
  }

  Future<void> _chargerTrajet() async {
    try {
      final t = await widget.charger(widget.trajetId);
      if (mounted) setState(() => _trajet = t);
    } catch (e) {
      if (mounted) setState(() => _erreurChargement = e);
    }
  }

  void _reessayer() {
    setState(() => _erreurChargement = null);
    _chargerTrajet();
  }

  @override
  void dispose() {
    _commentaire.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    if (_envoi) return;
    setState(() {
      _envoi = true;
      _erreurEnvoi = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.envoyer(widget.trajetId, _note, _commentaire.text.trim());
      if (!mounted) return;
      setState(() => _envoye = true);
      messenger.showSnackBar(
        SnackBar(content: Text(tr('Merci, votre avis a été envoyé.'))),
      );
    } catch (e) {
      if (mounted) setState(() => _erreurEnvoi = messageErreurDemandes(e));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _trajet;
    if (t == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Center(
          child: _erreurChargement == null
              ? const CircularProgressIndicator(
                  key: Key('chargement-trajet'),
                  color: CargoColors.go,
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        color: CargoColors.muted,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        messageErreurDemandes(_erreurChargement!),
                        key: const Key('erreur-trajet'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: CargoColors.muted),
                      ),
                      const SizedBox(height: 20),
                      CargoButton(
                        label: tr('Réessayer'),
                        outlined: true,
                        onPressed: _reessayer,
                      ),
                    ],
                  ),
                ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _Badge(tr('Trajet terminé'))),
              const SizedBox(height: 24),
              Center(
                child: CircleAvatar(
                  radius: 52,
                  backgroundColor: CargoColors.go,
                  child: Text(
                    initiales(t.conducteurNom),
                    style: CargoTheme.display(34, color: CargoColors.goDark),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                t.conducteurNom,
                textAlign: TextAlign.center,
                style: CargoTheme.display(24),
              ),
              const SizedBox(height: 10),
              Text(
                '${t.depart.adresse} → ${t.arrivee.adresse} · ${heure(t.dateHeure)}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: CargoColors.text2, fontSize: 15),
              ),
              const SizedBox(height: 40),
              if (_envoye) _Merci(note: _note) else ..._formulaire(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _formulaire() => [
    Text(
      tr('Notez votre trajet'),
      textAlign: TextAlign.center,
      style: CargoTheme.display(26),
    ),
    const SizedBox(height: 20),
    // Les étoiles et leur libellé dans une carte de verre.
    VerreLiquide(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      child: Column(
        children: [
          _Etoiles(note: _note, onChanged: (n) => setState(() => _note = n)),
          const SizedBox(height: 16),
          Text(
            _note == 0
                ? tr('Touchez une étoile pour noter')
                : tr('{libelle} · {n} sur 5', {
                    'libelle': tr(libellesNote[_note]),
                    'n': _note,
                  }),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _note == 0 ? CargoColors.text2 : CargoColors.go,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 24),
    TextField(
      controller: _commentaire,
      minLines: 3,
      maxLines: 5,
      maxLength: 300,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: tr('Ajouter un commentaire (facultatif)'),
        hintStyle: TextStyle(color: CargoColors.muted),
      ),
    ),
    const SizedBox(height: 12),
    if (_erreurEnvoi != null) ...[
      Text(
        _erreurEnvoi!,
        key: const Key('erreur-avis'),
        textAlign: TextAlign.center,
        style: const TextStyle(color: CargoColors.danger, fontSize: 15),
      ),
      const SizedBox(height: 12),
    ],
    CargoButton(
      label: tr('Envoyer mon avis'),
      loading: _envoi,
      onPressed: _note == 0 ? null : _envoyer,
    ),
  ];
}

class _Etoiles extends StatelessWidget {
  const _Etoiles({required this.note, required this.onChanged});
  final int note;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            key: ValueKey('etoile-$i'),
            tooltip: tr('{n} sur 5', {'n': i}),
            iconSize: 44,
            onPressed: () => onChanged(i),
            icon: Icon(
              i <= note ? Icons.star_rounded : Icons.star_outline_rounded,
              color: i <= note ? CargoColors.go : CargoColors.muted,
            ),
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) {
    // Pastille de verre, texte vert.
    return VerreLiquide(
      ombre: false,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      child: Text(
        texte.toUpperCase(),
        style: const TextStyle(
          color: CargoColors.go,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.6,
        ),
      ),
    );
  }
}

class _Merci extends StatelessWidget {
  const _Merci({required this.note});
  final int note;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.check_circle_rounded, color: CargoColors.go, size: 56),
        const SizedBox(height: 16),
        Text(tr('Merci !'), style: CargoTheme.display(26)),
        const SizedBox(height: 8),
        Text(
          tr(
            'Vous avez donné {n} sur 5. Votre avis aide les autres passagers.',
            {'n': note},
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(color: CargoColors.text2, fontSize: 15),
        ),
      ],
    );
  }
}
