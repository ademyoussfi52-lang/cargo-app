// Responsable : Dev A (Adem)
// Écran : Créer un compte (prénom, nom, téléphone, e-mail, mot de passe).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import 'auth_service.dart';
import 'validateurs.dart';
import 'widgets/champ_cargo.dart';

class InscriptionPage extends StatefulWidget {
  const InscriptionPage({super.key, this.auth});

  /// Injectable pour les tests.
  final AuthService? auth;

  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  final _form = GlobalKey<FormState>();
  final _prenom = TextEditingController();
  final _nom = TextEditingController();
  final _telephone = TextEditingController();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  final _confirmation = TextEditingController();
  bool _chargement = false;
  bool _dejaEnvoye = false;

  /// Conditions d'utilisation lues et acceptées : sinon le bouton reste grisé.
  bool _conditionsAcceptees = false;

  AuthService get _auth => widget.auth ?? AuthService.instance;

  @override
  void dispose() {
    for (final c in [
      _prenom,
      _nom,
      _telephone,
      _email,
      _motDePasse,
      _confirmation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _creer() async {
    if (!_conditionsAcceptees) return; // aussi pour « Terminé » au clavier
    setState(() => _dejaEnvoye = true);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _chargement = true);
    try {
      await _auth.inscrire(
        prenom: _prenom.text.trim(),
        nom: _nom.text.trim(),
        telephone: _telephone.text,
        email: _email.text,
        motDePasse: _motDePasse.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('Bienvenue {prenom} !', {'prenom': _prenom.text.trim()}),
          ),
          backgroundColor: CargoColors.surface2,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go(Routes.accueil);
    } on AuthException catch (e) {
      _erreur(e.message);
    } catch (_) {
      _erreur(tr('Une erreur est survenue. Réessayez.'));
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  void _erreur(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: CargoColors.surface2,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _retour() =>
      context.canPop() ? context.pop() : context.go(Routes.connexion);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CargoColors.bg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: tr('Retour'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _retour,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  autovalidateMode: _dejaEnvoye
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        tr('Créer un compte'),
                        style: CargoTheme.display(30),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr(
                          'Un seul compte pour voyager comme passager et proposer vos trajets comme conducteur.',
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          color: CargoColors.text2,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 32),
                      ChampCargo(
                        label: tr('Prénom'),
                        controller: _prenom,
                        hint: 'Adem',
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.givenName],
                        validator: (v) => Validateurs.nom(v, 'prénom'),
                      ),
                      const SizedBox(height: 14),
                      ChampCargo(
                        label: tr('Nom'),
                        controller: _nom,
                        hint: 'Youssfi',
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.familyName],
                        validator: (v) => Validateurs.nom(v, 'nom'),
                      ),
                      const SizedBox(height: 14),
                      ChampCargo(
                        label: tr('Numéro de téléphone'),
                        controller: _telephone,
                        prefixe: '+216',
                        hint: '22 345 678',
                        keyboardType: TextInputType.phone,
                        autofillHints: const [
                          AutofillHints.telephoneNumberNational,
                        ],
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d ]')),
                          LengthLimitingTextInputFormatter(11),
                        ],
                        validator: Validateurs.telephone,
                      ),
                      const SizedBox(height: 14),
                      ChampCargo(
                        label: tr('Adresse e-mail'),
                        controller: _email,
                        hint: 'nom@exemple.tn',
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: Validateurs.email,
                      ),
                      const SizedBox(height: 14),
                      ChampCargo(
                        label: tr('Mot de passe'),
                        controller: _motDePasse,
                        motDePasse: true,
                        hint: tr('6 caractères minimum'),
                        autofillHints: const [AutofillHints.newPassword],
                        validator: Validateurs.nouveauMotDePasse,
                      ),
                      const SizedBox(height: 14),
                      ChampCargo(
                        label: tr('Confirmer le mot de passe'),
                        controller: _confirmation,
                        motDePasse: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _creer(),
                        validator: (v) => v != _motDePasse.text
                            ? tr('Les mots de passe ne correspondent pas.')
                            : null,
                      ),
                      const SizedBox(height: 20),
                      _AccepterConditions(
                        acceptees: _conditionsAcceptees,
                        onChanged: (v) =>
                            setState(() => _conditionsAcceptees = v),
                      ),
                      const SizedBox(height: 20),
                      CargoButton(
                        label: tr('Créer mon compte'),
                        loading: _chargement,
                        onPressed: _conditionsAcceptees ? _creer : null,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tr('Déjà inscrit ?'),
                            style: TextStyle(
                              color: CargoColors.muted,
                              fontSize: 15,
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: CargoColors.go,
                              minimumSize: const Size(48, 48),
                            ),
                            onPressed: _chargement ? null : _retour,
                            child: Text(
                              tr('Se connecter'),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Case « J'ai lu et j'accepte les conditions d'utilisation » (toute la ligne
/// est cliquable) et le lien pour les lire.
class _AccepterConditions extends StatelessWidget {
  const _AccepterConditions({required this.acceptees, required this.onChanged});

  final bool acceptees;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onChanged(!acceptees),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Checkbox(
                  key: const Key('accepter-conditions'),
                  value: acceptees,
                  onChanged: (v) => onChanged(v ?? false),
                  activeColor: CargoColors.go,
                  checkColor: CargoColors.bg,
                  side: const BorderSide(color: CargoColors.muted, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    tr(
                      "J'ai lu et j'accepte les conditions d'utilisation de CarGo.",
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      color: CargoColors.text2,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: CargoColors.go,
            minimumSize: const Size(48, 44),
          ),
          onPressed: () => context.push(Routes.conditions),
          icon: const Icon(Icons.gavel_rounded, size: 18),
          label: Text(
            tr("Lire les conditions d'utilisation"),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
