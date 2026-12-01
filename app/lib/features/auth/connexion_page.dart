// Responsable : Dev A (Adem)
// Écran : Connexion (maquette semaine 3 « login »).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/choix_langue.dart';
import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import 'auth_service.dart';
import 'validateurs.dart';
import 'widgets/champ_cargo.dart';
import 'widgets/logo_cargo.dart';

class ConnexionPage extends StatefulWidget {
  const ConnexionPage({super.key, this.auth});

  /// Injectable pour les tests.
  final AuthService? auth;

  @override
  State<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends State<ConnexionPage> {
  final _form = GlobalKey<FormState>();
  final _telephone = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _chargement = false;
  bool _dejaEnvoye = false;

  AuthService get _auth => widget.auth ?? AuthService.instance;

  @override
  void dispose() {
    _telephone.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    setState(() => _dejaEnvoye = true);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _chargement = true);
    try {
      await _auth.connecter(
        telephone: _telephone.text,
        motDePasse: _motDePasse.text,
      );
      if (mounted) context.go(Routes.accueil);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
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
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 48),
                              const LogoCargo(taille: 64),
                              const SizedBox(height: 14),
                              Text(
                                tr('Covoiturez en toute confiance.'),
                                style: TextStyle(
                                  fontSize: 18,
                                  color: CargoColors.text2,
                                ),
                              ),
                              const SizedBox(height: 56),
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
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[\d ]'),
                                  ),
                                  LengthLimitingTextInputFormatter(11),
                                ],
                                validator: Validateurs.telephone,
                              ),
                              const SizedBox(height: 14),
                              ChampCargo(
                                label: tr('Mot de passe'),
                                controller: _motDePasse,
                                motDePasse: true,
                                hint: '••••••••',
                                autofillHints: const [AutofillHints.password],
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _seConnecter(),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? tr('Entrez votre mot de passe.')
                                    : null,
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: CargoColors.go,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    minimumSize: const Size(48, 48),
                                  ),
                                  onPressed: () => _erreur(
                                    tr(
                                      'Contactez le support CarGo pour réinitialiser votre mot de passe.',
                                    ),
                                  ),
                                  child: Text(
                                    tr('Mot de passe oublié ?'),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 36),
                              CargoButton(
                                label: tr('Se connecter'),
                                loading: _chargement,
                                onPressed: _seConnecter,
                              ),
                              const SizedBox(height: 14),
                              CargoButton(
                                label: tr('Créer un compte'),
                                outlined: true,
                                onPressed: _chargement
                                    ? null
                                    : () => context.push(Routes.inscription),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                tr(
                                  'En continuant, vous acceptez les conditions d\'utilisation de CarGo.',
                                ),
                                style: TextStyle(
                                  color: CargoColors.muted,
                                  fontSize: 14,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Choix de la langue, en haut à droite (à gauche en arabe).
            const PositionedDirectional(top: 8, end: 12, child: BoutonLangue()),
          ],
        ),
      ),
    );
  }
}
