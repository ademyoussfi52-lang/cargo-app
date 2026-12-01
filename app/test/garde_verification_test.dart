import 'package:cargo/features/profil/garde_verification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

/// Écran de test avec un bouton « PUBLIER » protégé par la garde.
Widget _app({
  required Future<bool> Function() estVerifie,
  required void Function(bool) resultat,
  bool verifReussie = true,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (ctx, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => resultat(
                await exigerVerification(ctx, estVerifie: estVerifie),
              ),
              child: const Text('PUBLIER'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/verification',
        builder: (ctx, _) => Scaffold(
          body: TextButton(
            onPressed: () => ctx.pop(verifReussie),
            child: const Text('ECRAN VERIFICATION'),
          ),
        ),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('compte vérifié → on publie directement, sans fenêtre', (
    t,
  ) async {
    bool? ok;
    await t.pumpWidget(
      _app(estVerifie: () async => true, resultat: (r) => ok = r),
    );
    await t.tap(find.text('PUBLIER'));
    await t.pumpAndSettle();
    expect(ok, isTrue);
    expect(find.text('Vérifier mon identité'), findsNothing);
  });

  testWidgets('non vérifié → fenêtre ; « Plus tard » → on ne publie pas', (
    t,
  ) async {
    bool? ok;
    await t.pumpWidget(
      _app(estVerifie: () async => false, resultat: (r) => ok = r),
    );
    await t.tap(find.text('PUBLIER'));
    await t.pumpAndSettle();
    expect(find.text('Vérifiez votre identité'), findsOneWidget);
    await t.tap(find.text('Plus tard'));
    await t.pumpAndSettle();
    expect(ok, isFalse);
  });

  testWidgets(
    'non vérifié → « Vérifier mon identité » → vérification réussie → on publie',
    (t) async {
      bool? ok;
      await t.pumpWidget(
        _app(estVerifie: () async => false, resultat: (r) => ok = r),
      );
      await t.tap(find.text('PUBLIER'));
      await t.pumpAndSettle();
      await t.tap(find.text('Vérifier mon identité'));
      await t.pumpAndSettle();
      await t.tap(find.text('ECRAN VERIFICATION'));
      await t.pumpAndSettle();
      expect(ok, isTrue);
    },
  );

  testWidgets('vérification abandonnée → on ne publie pas', (t) async {
    bool? ok;
    await t.pumpWidget(
      _app(
        estVerifie: () async => false,
        resultat: (r) => ok = r,
        verifReussie: false,
      ),
    );
    await t.tap(find.text('PUBLIER'));
    await t.pumpAndSettle();
    await t.tap(find.text('Vérifier mon identité'));
    await t.pumpAndSettle();
    await t.tap(find.text('ECRAN VERIFICATION'));
    await t.pumpAndSettle();
    expect(ok, isFalse);
  });

  testWidgets('serveur injoignable → message, on ne publie pas', (t) async {
    bool? ok;
    await t.pumpWidget(
      _app(
        estVerifie: () async => throw Exception('réseau'),
        resultat: (r) => ok = r,
      ),
    );
    await t.tap(find.text('PUBLIER'));
    await t.pumpAndSettle();
    expect(ok, isFalse);
    expect(
      find.textContaining('Impossible de vérifier votre compte'),
      findsOneWidget,
    );
  });

  testWidgets('la fenêtre « Vérifiez votre identité » est en verre', (t) async {
    await t.pumpWidget(_app(estVerifie: () async => false, resultat: (_) {}));
    await t.tap(find.text('PUBLIER'));
    await t.pumpAndSettle();

    expect(
      find.ancestor(
        of: find.text('Vérifiez votre identité'),
        matching: find.byWidgetPredicate(
          (w) => w is VerreLiquide && w.flou > 0,
        ),
      ),
      findsOneWidget,
    );
  });
}
