import 'package:cargo/features/auth/auth_service.dart';
import 'package:cargo/features/auth/connexion_page.dart';
import 'package:cargo/features/auth/inscription_page.dart';
import 'package:cargo/features/auth/mot_de_passe_oublie_page.dart';
import 'package:cargo/features/auth/validateurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/core/widgets/cargo_widgets.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

/// Faux service : enregistre les appels, peut simuler une erreur.
class FauxAuth extends AuthService {
  String? erreur;
  final appels = <String>[];

  @override
  Future<void> connecter({
    required String identifiant,
    required String motDePasse,
  }) async {
    appels.add('connecter:$identifiant');
    if (erreur != null) throw AuthException(erreur!);
  }

  @override
  Future<void> inscrire({
    required String prenom,
    required String nom,
    required String telephone,
    required String email,
    required String motDePasse,
  }) async {
    appels.add('inscrire:$prenom $nom $telephone $email');
    if (erreur != null) throw AuthException(erreur!);
  }

  @override
  Future<String> demanderNouveauMotDePasse(String identifiant) async {
    appels.add('oubli:$identifiant');
    if (erreur != null) throw AuthException(erreur!);
    return 'a•••@exemple.tn';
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
      GoRoute(
        path: '/mot-de-passe-oublie',
        builder: (_, _) => const Scaffold(body: Text('OUBLI')),
      ),
      GoRoute(
        path: '/conditions',
        builder: (_, _) => const Scaffold(body: Text('CONDITIONS')),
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
    test('affichage du numéro', () {
      expect(AuthService.formaterTelephone('22345678'), '+216 22 345 678');
    });
    test('messages d\'erreur en français', () {
      expect(
        AuthService.messageErreur('invalid-credential'),
        'Numéro, e-mail ou mot de passe incorrect.',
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
    test('e-mail', () {
      expect(Validateurs.email(''), 'Entrez votre adresse e-mail.');
      expect(Validateurs.email('adem@'), 'Adresse e-mail invalide.');
      expect(Validateurs.email('adem.youssfi@exemple.tn'), isNull);
    });
    test('identifiant : numéro ou e-mail', () {
      expect(
        Validateurs.identifiant(''),
        'Entrez votre numéro ou votre e-mail.',
      );
      expect(
        Validateurs.identifiant('1234'),
        'Numéro à 8 chiffres ou adresse e-mail valide.',
      );
      expect(Validateurs.identifiant('22 345 678'), isNull);
      expect(Validateurs.identifiant('adem@exemple.tn'), isNull);
    });
  });

  group('AuthService', () {
    test('reconnaît un e-mail', () {
      expect(AuthService.estEmail(' Adem@Exemple.tn '), isTrue);
      expect(AuthService.estEmail('22345678'), isFalse);
    });
    test('messages des erreurs du serveur', () {
      expect(
        AuthService.messageServeur('TELEPHONE_DEJA_UTILISE'),
        'Un compte existe déjà avec ce numéro.',
      );
      expect(
        AuthService.messageServeur('EMAIL_DEJA_UTILISE'),
        'Un compte existe déjà avec cet e-mail.',
      );
      expect(
        AuthService.messageServeur('IDENTIFIANTS_INCORRECTS'),
        'Numéro, e-mail ou mot de passe incorrect.',
      );
      expect(
        AuthService.messageServeur('COMPTE_INTROUVABLE'),
        'Aucun compte avec ce numéro ou cet e-mail.',
      );
      expect(
        AuthService.messageServeur('AUCUN_EMAIL'),
        "Aucun e-mail n'est lié à ce compte.",
      );
      expect(
        AuthService.messageServeur('TELEPHONE_INVALIDE'),
        'Numéro de téléphone invalide.',
      );
      expect(
        AuthService.messageServeur('TROP_DE_TENTATIVES'),
        'Trop de tentatives. Réessayez dans quelques minutes.',
      );
      expect(
        AuthService.messageServeur('ENVOI_IMPOSSIBLE'),
        'Une erreur est survenue. Réessayez.',
      );
    });
  });

  group('ConnexionPage', () {
    testWidgets('l\'identifiant ne suggère plus d\'e-mail en exemple', (
      t,
    ) async {
      await t.pumpWidget(_app(ConnexionPage(auth: FauxAuth())));
      expect(find.text('22 345 678'), findsOneWidget);
      expect(find.textContaining('nom@exemple.tn'), findsNothing);
      // Le mot de passe garde ses points d'exemple.
      expect(find.text('••••••••'), findsOneWidget);
    });

    testWidgets('affiche les erreurs si les champs sont vides', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(ConnexionPage(auth: auth)));
      await t.tap(find.text('Se connecter'));
      await t.pump();
      expect(find.text('Entrez votre numéro ou votre e-mail.'), findsOneWidget);
      expect(find.text('Entrez votre mot de passe.'), findsOneWidget);
      expect(auth.appels, isEmpty);
    });

    testWidgets('connexion avec un e-mail', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(ConnexionPage(auth: auth)));
      await t.enterText(find.byType(TextField).at(0), 'adem@exemple.tn');
      await t.enterText(find.byType(TextField).at(1), 'secret1');
      await t.tap(find.text('Se connecter'));
      await t.pumpAndSettle();
      expect(auth.appels, ['connecter:adem@exemple.tn']);
      expect(find.text('ACCUEIL'), findsOneWidget);
    });

    testWidgets('« Mot de passe oublié ? » ouvre sa page', (t) async {
      await t.pumpWidget(_app(ConnexionPage(auth: FauxAuth())));
      await t.tap(find.text('Mot de passe oublié ?'));
      await t.pumpAndSettle();
      expect(find.text('OUBLI'), findsOneWidget);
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
      // Petite fenêtre rouge bien lisible : fond rouge, texte blanc, icône d'erreur.
      final fenetre = t.widget<SnackBar>(find.byType(SnackBar));
      expect(fenetre.backgroundColor, CargoColors.danger);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      final texte = t.widget<Text>(
        find.text('Numéro ou mot de passe incorrect.'),
      );
      expect(texte.style?.color, Colors.white);
    });

    testWidgets('« Créer un compte » ouvre l\'inscription', (t) async {
      await t.pumpWidget(_app(ConnexionPage(auth: FauxAuth())));
      await t.tap(find.text('Créer un compte'));
      await t.pumpAndSettle();
      expect(find.text('INSCRIPTION'), findsOneWidget);
    });
  });

  group('InscriptionPage', () {
    // Champs : 0 prénom, 1 nom, 2 téléphone, 3 e-mail, 4 mot de passe, 5 confirmation.
    final caseConditions = find.byKey(const Key('accepter-conditions'));

    Future<void> remplir(
      WidgetTester t, {
      String email = 'adem@exemple.tn',
      String confirmation = 'secret1',
      bool accepter = true,
    }) async {
      final champs = find.byType(TextField);
      await t.enterText(champs.at(0), 'Adem');
      await t.enterText(champs.at(1), 'Youssfi');
      await t.enterText(champs.at(2), '22 345 678');
      await t.enterText(champs.at(3), email);
      await t.enterText(champs.at(4), 'secret1');
      await t.enterText(champs.at(5), confirmation);
      if (accepter) {
        await t.ensureVisible(caseConditions);
        await t.tap(caseConditions);
        await t.pump();
      }
    }

    Future<void> creer(WidgetTester t) async {
      await t.ensureVisible(find.text('Créer mon compte'));
      await t.tap(find.text('Créer mon compte'));
    }

    /// Le bouton « Créer mon compte » est-il cliquable ?
    bool boutonActif(WidgetTester t) =>
        t
            .widget<CargoButton>(
              find.widgetWithText(CargoButton, 'Créer mon compte'),
            )
            .onPressed !=
        null;

    testWidgets(
      'le bouton reste grisé tant que les conditions ne sont pas acceptées',
      (t) async {
        final auth = FauxAuth();
        await t.pumpWidget(_app(InscriptionPage(auth: auth)));
        await remplir(t, accepter: false);
        expect(boutonActif(t), isFalse);

        // Toucher le bouton grisé ou « Terminé » au clavier : rien n'est envoyé.
        await creer(t);
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        expect(auth.appels, isEmpty);

        await t.tap(caseConditions);
        await t.pump();
        expect(boutonActif(t), isTrue);

        // Décocher la case grise le bouton à nouveau.
        await t.tap(caseConditions);
        await t.pump();
        expect(boutonActif(t), isFalse);
      },
    );

    testWidgets("plus de phrase « Un seul compte… » sous le titre", (t) async {
      await t.pumpWidget(_app(InscriptionPage(auth: FauxAuth())));
      expect(find.text('Créer un compte'), findsOneWidget);
      expect(find.textContaining('Un seul compte'), findsNothing);
    });

    testWidgets('toucher la phrase coche aussi la case', (t) async {
      await t.pumpWidget(_app(InscriptionPage(auth: FauxAuth())));
      const phrase =
          "J'ai lu et j'accepte les conditions d'utilisation de CarGo.";
      await t.ensureVisible(find.text(phrase));
      await t.tap(find.text(phrase));
      await t.pump();
      expect(t.widget<Checkbox>(caseConditions).value, isTrue);
    });

    testWidgets("« Lire les conditions d'utilisation » ouvre la page", (
      t,
    ) async {
      await t.pumpWidget(_app(InscriptionPage(auth: FauxAuth())));
      final lien = find.text("Lire les conditions d'utilisation");
      await t.ensureVisible(lien);
      await t.tap(lien);
      await t.pumpAndSettle();
      expect(find.text('CONDITIONS'), findsOneWidget);
    });

    testWidgets('mots de passe différents refusés', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(InscriptionPage(auth: auth)));
      await remplir(t, confirmation: 'secret2');
      await creer(t);
      await t.pump();
      expect(
        find.text('Les mots de passe ne correspondent pas.'),
        findsOneWidget,
      );
      expect(auth.appels, isEmpty);
    });

    testWidgets('e-mail invalide refusé', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(InscriptionPage(auth: auth)));
      await remplir(t, email: 'adem@');
      await creer(t);
      await t.pump();
      expect(find.text('Adresse e-mail invalide.'), findsOneWidget);
      expect(auth.appels, isEmpty);
    });

    testWidgets(
      '« Suivant » passe du mot de passe à la confirmation (pas au bouton œil)',
      (t) async {
        await t.pumpWidget(_app(InscriptionPage(auth: FauxAuth())));
        final champs = find.byType(TextField);
        await t.showKeyboard(champs.at(4));
        await t.testTextInput.receiveAction(TextInputAction.next);
        await t.pump();
        final confirmation = t.widget<TextField>(champs.at(5));
        expect(confirmation.focusNode!.hasFocus, isTrue);
      },
    );

    testWidgets('« Terminé » sur le dernier champ envoie le formulaire', (
      t,
    ) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(InscriptionPage(auth: auth)));
      await remplir(t);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(auth.appels, hasLength(1));
    });

    testWidgets('inscription réussie → Accueil', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(InscriptionPage(auth: auth)));
      await remplir(t);
      await creer(t);
      await t.pumpAndSettle();
      expect(auth.appels, ['inscrire:Adem Youssfi 22 345 678 adem@exemple.tn']);
      expect(find.text('ACCUEIL'), findsOneWidget);
    });
  });

  group('MotDePasseOubliePage', () {
    testWidgets('champ vide refusé', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(MotDePasseOubliePage(auth: auth)));
      await t.tap(find.text('Envoyer le lien'));
      await t.pump();
      expect(find.text('Entrez votre numéro ou votre e-mail.'), findsOneWidget);
      expect(auth.appels, isEmpty);
    });

    testWidgets("envoie le lien et affiche l'e-mail masqué", (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(MotDePasseOubliePage(auth: auth)));
      await t.enterText(find.byType(TextField), '22 345 678');
      await t.tap(find.text('Envoyer le lien'));
      await t.pumpAndSettle();
      expect(auth.appels, ['oubli:22 345 678']);
      expect(find.textContaining('a•••@exemple.tn'), findsOneWidget);
      expect(find.text('Retour à la connexion'), findsOneWidget);
    });

    testWidgets('« Lien envoyé ! » : icône dans un rond de verre', (t) async {
      final auth = FauxAuth();
      await t.pumpWidget(_app(MotDePasseOubliePage(auth: auth)));
      await t.enterText(find.byType(TextField), '22 345 678');
      await t.tap(find.text('Envoyer le lien'));
      await t.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.byIcon(Icons.mark_email_read_outlined),
          matching: find.byType(VerreLiquide),
        ),
        findsOneWidget,
      );
    });

    testWidgets('erreur du serveur affichée', (t) async {
      final auth = FauxAuth()
        ..erreur = 'Aucun compte avec ce numéro ou cet e-mail.';
      await t.pumpWidget(_app(MotDePasseOubliePage(auth: auth)));
      await t.enterText(find.byType(TextField), 'inconnu@exemple.tn');
      await t.tap(find.text('Envoyer le lien'));
      await t.pumpAndSettle();
      expect(
        find.text('Aucun compte avec ce numéro ou cet e-mail.'),
        findsOneWidget,
      );
      expect(find.text('Retour à la connexion'), findsNothing);
    });
  });
}
