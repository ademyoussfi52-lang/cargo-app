import 'package:cargo/features/auth/auth_service.dart';
import 'package:cargo/features/auth/connexion_page.dart';
import 'package:cargo/features/auth/inscription_page.dart';
import 'package:cargo/features/auth/validateurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

/// Faux service : enregistre les appels, peut simuler une erreur.
class FauxAuth extends AuthService {
  String? erreur;
  final appels = <String>[];

  @override
  Future<void> connecter({
    required String telephone,
    required String motDePasse,
  }) async {
    appels.add('connecter:$telephone');
    if (erreur != null) throw AuthException(erreur!);
  }

  @override
  Future<void> inscrire({
    required String prenom,
    required String nom,
    required String telephone,
    required String motDePasse,
  }) async {
    appels.add('inscrire:$prenom $nom $telephone');
    if (erreur != null) throw AuthException(erreur!);
  }
}

Widget _app(Widget page) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => page),
      GoRoute(
        path: '/accueil',
        builder: (_, _) => const Scaffold(body: Text('ACCUEIL')),
      ),
      GoRoute(
        path: '/inscription',
        builder: (_, _) => const Scaffold(body: Text('INSCRIPTION')),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('AuthService.normaliserTelephone', () {
    test('accepte les formats courants', () {
      expect(AuthService.normaliserTelephone('22 345 678'), '22345678');
      expect(AuthService.normaliserTelephone('+216 22 345 678'), '22345678');
      expect(AuthService.normaliserTelephone('0021698765432'), '98765432');
    });
    test('refuse les numéros invalides', () {
      expect(AuthService.normaliserTelephone('1234567'), isNull);
      expect(
        AuthService.normaliserTelephone('12345678'),
        isNull,
      ); // ne commence pas par 2-9
      expect(AuthService.normaliserTelephone(''), isNull);
    });
    test('identifiant interne et affichage', () {
      expect(AuthService.identifiant('22345678'), '21622345678@cargo.tn');
      expect(AuthService.formaterTelephone('22345678'), '+216 22 345 678');
    });
    test('messages d\'erreur en français', () {
      expect(
        AuthService.messageErreur('invalid-credential'),
        'Numéro ou mot de passe incorrect.',
      );
      expect(
        AuthService.messageErreur('email-already-in-use'),
        contains('existe déjà'),
      );
    });
  });

  group('Validateurs', () {
    test('mot de passe', () {
      expect(Validateurs.nouveauMotDePasse('abc'), '6 caractères minimum.');
      expect(Validateurs.nouveauMotDePasse('abcdef'), isNull);
    });
    test('nom', () {
      expect(Validateurs.nom('', 'nom'), 'Entrez votre nom.');
      expect(Validateurs.nom('Ben Ali', 'nom'), isNull);
    });
  });

  group('ConnexionPage', () {
    testWidgets('affiche les erreurs si les champs sont vides', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(ConnexionPage(auth: auth)));
      await t.tap(find.text('Se connecter'));
      await t.pump();
      expect(find.text('Entrez votre numéro de téléphone.'), findsOneWidget);
      expect(find.text('Entrez votre mot de passe.'), findsOneWidget);
      expect(auth.appels, isEmpty);
    });

    testWidgets('connexion réussie → Accueil', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(ConnexionPage(auth: auth)));
      await t.enterText(find.byType(TextField).at(0), '22345678');
      await t.enterText(find.byType(TextField).at(1), 'secret1');
      await t.tap(find.text('Se connecter'));
      await t.pumpAndSettle();
      expect(auth.appels, ['connecter:22345678']);
      expect(find.text('ACCUEIL'), findsOneWidget);
    });

    testWidgets('erreur du serveur affichée', (t) async {
      final auth = FauxAuth()..erreur = 'Numéro ou mot de passe incorrect.';
      await t.pumpWidget(_app(ConnexionPage(auth: auth)));
      await t.enterText(find.byType(TextField).at(0), '22345678');
      await t.enterText(find.byType(TextField).at(1), 'mauvais');
      await t.tap(find.text('Se connecter'));
      await t.pumpAndSettle();
      expect(find.text('Numéro ou mot de passe incorrect.'), findsOneWidget);
      expect(find.text('ACCUEIL'), findsNothing);
    });

    testWidgets('« Créer un compte » ouvre l\'inscription', (t) async {
      await t.pumpWidget(_app(ConnexionPage(auth: FauxAuth())));
      await t.tap(find.text('Créer un compte'));
      await t.pumpAndSettle();
      expect(find.text('INSCRIPTION'), findsOneWidget);
    });
  });

  group('InscriptionPage', () {
    testWidgets('mots de passe différents refusés', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(InscriptionPage(auth: auth)));
      final champs = find.byType(TextField);
      await t.enterText(champs.at(0), 'Adem');
      await t.enterText(champs.at(1), 'Youssfi');
      await t.enterText(champs.at(2), '22345678');
      await t.enterText(champs.at(3), 'secret1');
      await t.enterText(champs.at(4), 'secret2');
      await t.ensureVisible(find.text('Créer mon compte'));
      await t.tap(find.text('Créer mon compte'));
      await t.pump();
      expect(
        find.text('Les mots de passe ne correspondent pas.'),
        findsOneWidget,
      );
      expect(auth.appels, isEmpty);
    });

    testWidgets(
      '« Suivant » passe du mot de passe à la confirmation (pas au bouton œil)',
      (t) async {
        await t.pumpWidget(_app(InscriptionPage(auth: FauxAuth())));
        final champs = find.byType(TextField);
        await t.showKeyboard(champs.at(3));
        await t.testTextInput.receiveAction(TextInputAction.next);
        await t.pump();
        final confirmation = t.widget<TextField>(champs.at(4));
        expect(confirmation.focusNode!.hasFocus, isTrue);
      },
    );

    testWidgets('« Terminé » sur le dernier champ envoie le formulaire', (
      t,
    ) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(InscriptionPage(auth: auth)));
      final champs = find.byType(TextField);
      await t.enterText(champs.at(0), 'Adem');
      await t.enterText(champs.at(1), 'Youssfi');
      await t.enterText(champs.at(2), '22345678');
      await t.enterText(champs.at(3), 'secret1');
      await t.enterText(champs.at(4), 'secret1');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(auth.appels, hasLength(1));
    });

    testWidgets('inscription réussie → Accueil', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(InscriptionPage(auth: auth)));
      final champs = find.byType(TextField);
      await t.enterText(champs.at(0), 'Adem');
      await t.enterText(champs.at(1), 'Youssfi');
      await t.enterText(champs.at(2), '22 345 678');
      await t.enterText(champs.at(3), 'secret1');
      await t.enterText(champs.at(4), 'secret1');
      await t.ensureVisible(find.text('Créer mon compte'));
      await t.tap(find.text('Créer mon compte'));
      await t.pumpAndSettle();
      expect(auth.appels, ['inscrire:Adem Youssfi 22 345 678']);
      expect(find.text('ACCUEIL'), findsOneWidget);
    });
  });
}
