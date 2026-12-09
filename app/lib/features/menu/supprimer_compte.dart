// Responsable : Dev A (Adem) — Paramètres › « Supprimer le compte » : fenêtre de confirmation.
// Le mot de passe est redemandé ; le serveur (users.ts › supprimerCompte) efface tout.
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../core/widgets/verre_liquide.dart';
import '../auth/widgets/champ_cargo.dart';

/// « Pop élastique », comme la fenêtre « Langue ».
const _pop = Cubic(0.3, 1.6, 0.5, 1);

/// Ouvre la confirmation. Renvoie `true` si le compte a été supprimé.
Future<bool> showSupprimerCompte(
  BuildContext context,
  Future<void> Function(String motDePasse) supprimer,
) async {
  final supprime = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true, // toucher à côté = annuler
    barrierLabel: tr('Annuler'),
    barrierColor: Colors.black.withValues(alpha: 0.6),
    transitionDuration: const Duration(milliseconds: 480),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: anim,
        curve: const Interval(0, 0.2),
        reverseCurve: Curves.easeIn,
      ),
      child: ScaleTransition(
        scale: CurvedAnimation(
          parent: anim,
          curve: _pop,
          reverseCurve: Curves.easeInCubic,
        ),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: VerreLiquide(
              flou: 22,
              couleurBord: CargoColors.danger,
              borderRadius: const BorderRadius.all(Radius.circular(28)),
              child: Material(
                type: MaterialType.transparency,
                child: _Confirmation(supprimer),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return supprime ?? false;
}

class _Confirmation extends StatefulWidget {
  const _Confirmation(this.supprimer);
  final Future<void> Function(String motDePasse) supprimer;

  @override
  State<_Confirmation> createState() => _ConfirmationState();
}

class _ConfirmationState extends State<_Confirmation> {
  final _form = GlobalKey<FormState>();
  final _motDePasse = TextEditingController();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _confirmer() async {
    setState(() => _erreur = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _enCours = true);
    try {
      await widget.supprimer(_motDePasse.text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _enCours = false;
          _erreur = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: CargoColors.danger,
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(tr('Supprimer le compte ?'), style: CargoTheme.display(24)),
            const SizedBox(height: 8),
            Text(
              tr(
                'Votre profil, vos trajets, vos demandes et vos documents seront effacés définitivement. Cette action est irréversible.',
              ),
              style: const TextStyle(color: CargoColors.text2, height: 1.4),
            ),
            const SizedBox(height: 20),
            ChampCargo(
              key: const Key('champ-mdp-suppression'),
              label: tr('Mot de passe'),
              controller: _motDePasse,
              motDePasse: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              validator: (v) => (v == null || v.isEmpty)
                  ? tr('Entrez votre mot de passe.')
                  : null,
              onSubmitted: (_) => _confirmer(),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 12),
              Text(_erreur!, style: const TextStyle(color: CargoColors.danger)),
            ],
            const SizedBox(height: 20),
            CargoButton(
              key: const Key('bouton-confirmer-suppression'),
              label: tr('Supprimer définitivement'),
              danger: true,
              loading: _enCours,
              onPressed: _confirmer,
            ),
            const SizedBox(height: 10),
            CargoButton(
              label: tr('Annuler'),
              outlined: true,
              onPressed: _enCours
                  ? null
                  : () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
