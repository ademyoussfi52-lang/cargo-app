// Responsable : Dev A (Adem)
// Écran : Mot de passe oublié. L'utilisateur saisit son numéro ou son e-mail ;
// Firebase envoie un lien à l'e-mail du compte ; le lien ouvre une page pour
// choisir un nouveau mot de passe, puis il se reconnecte.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import 'auth_service.dart';
import 'validateurs.dart';
import 'widgets/champ_cargo.dart';
import '../../core/widgets/verre_liquide.dart';

class MotDePasseOubliePage extends StatefulWidget {
  const MotDePasseOubliePage({super.key, this.auth});

  /// Injectable pour les tests.
  final AuthService? auth;

  @override
  State<MotDePasseOubliePage> createState() => _MotDePasseOubliePageState();
}

class _MotDePasseOubliePageState extends State<MotDePasseOubliePage> {
  final _form = GlobalKey<FormState>();
  final _identifiant = TextEditingController();
  bool _chargement = false;
  bool _dejaEnvoye = false;

  /// E-mail masqué où le lien a été envoyé (null tant que rien n'est envoyé).
  String? _envoyeA;

  AuthService get _auth => widget.auth ?? AuthService.instance;

  @override
  void dispose() {
    _identifiant.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    setState(() => _dejaEnvoye = true);
    // « Renvoyer le lien » : le formulaire n'est plus affiché, la saisie est déjà validée.
    if (_envoyeA == null && !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _chargement = true);
    try {
      final email = await _auth.demanderNouveauMotDePasse(_identifiant.text);
      if (mounted) setState(() => _envoyeA = email);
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
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _envoyeA == null ? _formulaire() : _confirmation(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formulaire() {
    return Form(
      key: _form,
      autovalidateMode: _dejaEnvoye
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        key: const ValueKey('formulaire'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Mot de passe oublié'), style: CargoTheme.display(30)),
          const SizedBox(height: 10),
          Text(
            tr(
              'Entrez le numéro ou l\'e-mail de votre compte. Nous enverrons à votre e-mail un lien pour choisir un nouveau mot de passe.',
            ),
            style: TextStyle(
              fontSize: 16,
              color: CargoColors.text2,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 32),
          ChampCargo(
            label: tr('Numéro ou e-mail'),
            controller: _identifiant,
            hint: tr('22 345 678 ou nom@exemple.tn'),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _envoyer(),
            validator: Validateurs.identifiant,
          ),
          const SizedBox(height: 32),
          CargoButton(
            label: tr('Envoyer le lien'),
            loading: _chargement,
            onPressed: _envoyer,
          ),
        ],
      ),
    );
  }

  Widget _confirmation() {
    return Column(
      key: const ValueKey('confirmation'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Align(
          alignment: AlignmentDirectional.centerStart,
          // Rond de verre autour de l'icône.
          child: const VerreLiquide(
            borderRadius: BorderRadius.all(Radius.circular(999)),
            child: SizedBox.square(
              dimension: 64,
              child: Icon(
                Icons.mark_email_read_outlined,
                color: CargoColors.go,
                size: 32,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(tr('Lien envoyé !'), style: CargoTheme.display(30)),
        const SizedBox(height: 10),
        Text(
          tr(
            'Un lien a été envoyé à {email}. Ouvrez-le pour choisir un nouveau mot de passe, puis reconnectez-vous.',
            {'email': _envoyeA},
          ),
          style: TextStyle(
            fontSize: 16,
            color: CargoColors.text2,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr('Rien reçu ? Regardez dans les courriers indésirables.'),
          style: TextStyle(
            fontSize: 14,
            color: CargoColors.muted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 32),
        CargoButton(
          label: tr('Retour à la connexion'),
          onPressed: () => context.go(Routes.connexion),
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: CargoColors.go,
            minimumSize: const Size(48, 48),
          ),
          onPressed: _chargement ? null : _envoyer,
          child: Text(
            tr('Renvoyer le lien'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
