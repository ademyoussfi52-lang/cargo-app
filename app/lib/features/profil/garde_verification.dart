// Responsable : Dev A (Adem)
// Garde « identité vérifiée » : à appeler avant toute publication de trajet.
//
//   if (!await exigerVerification(context)) return;   // puis publier
//
// - compte déjà vérifié → true tout de suite ;
// - sinon fenêtre « Vérifiez votre identité » → écran Vérification → true si réussi ;
// - « Plus tard », vérification abandonnée ou serveur injoignable → false.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import 'profil_page.dart' show chargerProfilServeur;

/// Signature injectable (tests) : la garde utilisée par un écran.
typedef VerifierIdentite = Future<bool> Function(BuildContext context);

Future<bool> _estVerifieServeur() async =>
    (await chargerProfilServeur(null)).estVerifie;

Future<bool> exigerVerification(
  BuildContext context, {
  Future<bool> Function()? estVerifie,
}) async {
  final bool verifie;
  try {
    verifie = await (estVerifie ?? _estVerifieServeur)();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'Impossible de vérifier votre compte. Vérifiez votre connexion et réessayez.',
              ),
            ),
            backgroundColor: CargoColors.surface2,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
    return false;
  }
  if (verifie) return true;
  if (!context.mounted) return false;

  final allerVerifier = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: CargoColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              color: CargoColors.go,
              size: 40,
            ),
            const SizedBox(height: 14),
            Text(
              tr('Vérifiez votre identité'),
              textAlign: TextAlign.center,
              style: CargoTheme.display(22),
            ),
            const SizedBox(height: 10),
            Text(
              tr(
                "Avant votre premier trajet publié, ajoutez votre CIN et votre permis. Cette étape n'est demandée qu'une seule fois.",
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CargoColors.text2,
                fontSize: 15.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            CargoButton(
              label: tr('Vérifier mon identité'),
              onPressed: () => Navigator.pop(ctx, true),
            ),
            const SizedBox(height: 10),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: CargoColors.text2,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr('Plus tard'), style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    ),
  );
  if (allerVerifier != true || !context.mounted) return false;

  final reussi = await context.push<bool>(Routes.verification);
  return reussi == true;
}
