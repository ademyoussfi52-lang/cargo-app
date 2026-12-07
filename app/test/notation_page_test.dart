import 'package:cargo/core/theme/app_theme.dart';
import 'package:cargo/features/avis/notation_page.dart';
import 'package:cargo/features/demandes/serveur_demandes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';
import 'package:cargo/models/models.dart';

import 'outils_demandes.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  /// Avis envoyés au faux serveur : (trajetId, note, commentaire).
  late List<(String, int, String)> avis;

  Future<void> afficher(
    WidgetTester tester, {
    Trajet? trajet,
    ChargeurTrajet? charger,
    Object? erreurEnvoi,
  }) async {
    avis = [];
    tester.view.physicalSize = const Size(1200, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: CargoTheme.dark,
        home: NotationPage(
          trajetId: trajetExemple.id,
          trajet: charger == null ? (trajet ?? trajetExemple) : null,
          charger: charger ?? (_) async => trajetExemple,
          envoyer: (id, note, commentaire) async {
            if (erreurEnvoi != null) throw erreurEnvoi;
            avis.add((id, note, commentaire));
          },
        ),
      ),
    );
  }

  FilledButton bouton(WidgetTester tester) => tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Envoyer mon avis'),
  );

  testWidgets('Affiche le conducteur et le trajet', (tester) async {
    await afficher(tester);
    expect(find.text('TRAJET TERMINÉ'), findsOneWidget);
    expect(find.text('Youssef'), findsOneWidget);
    expect(find.text('YO'), findsOneWidget);
    expect(find.text("Ariana → Campus SUP'COM · 08:00"), findsOneWidget);
    expect(find.text('Notez votre trajet'), findsOneWidget);
  });

  testWidgets('Envoi impossible tant qu’aucune étoile n’est choisie', (
    tester,
  ) async {
    await afficher(tester);
    expect(find.text('Touchez une étoile pour noter'), findsOneWidget);
    expect(bouton(tester).onPressed, isNull);
  });

  testWidgets('Toucher la 4e étoile : « Très bien · 4 sur 5 »', (tester) async {
    await afficher(tester);
    await tester.tap(find.byKey(const ValueKey('etoile-4')));
    await tester.pump();
    expect(find.text('Très bien · 4 sur 5'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
    expect(bouton(tester).onPressed, isNotNull);
  });

  testWidgets('Envoyer affiche le remerciement', (tester) async {
    await afficher(tester);
    await tester.tap(find.byKey(const ValueKey('etoile-5')));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Conducteur ponctuel');
    await tester.tap(find.text('Envoyer mon avis'));
    await tester.pump();
    await tester.pump();
    expect(avis, [('trajet-1', 5, 'Conducteur ponctuel')]);
    expect(find.text('Merci !'), findsOneWidget);
    expect(find.textContaining('5 sur 5'), findsOneWidget);
    expect(find.text('Envoyer mon avis'), findsNothing);
  });

  testWidgets('Déjà noté : message du serveur, formulaire gardé', (
    tester,
  ) async {
    await afficher(tester, erreurEnvoi: erreurServeur('already-exists'));
    await tester.tap(find.byKey(const ValueKey('etoile-3')));
    await tester.pump();
    await tester.tap(find.text('Envoyer mon avis'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Vous avez déjà noté ce trajet.'), findsOneWidget);
    expect(find.text('Merci !'), findsNothing);
    expect(find.text('Envoyer mon avis'), findsOneWidget);
  });

  testWidgets('Ouvert par son lien : charge le trajet depuis le serveur', (
    tester,
  ) async {
    final demandes = <String>[];
    await afficher(
      tester,
      charger: (id) async {
        demandes.add(id);
        return trajetExemple;
      },
    );
    expect(find.byKey(const Key('chargement-trajet')), findsOneWidget);
    await tester.pump();

    expect(demandes, ['trajet-1']);
    expect(find.text('Youssef'), findsOneWidget);
    expect(find.text('Notez votre trajet'), findsOneWidget);
  });

  testWidgets('Trajet introuvable : message et « Réessayer »', (tester) async {
    var essais = 0;
    await afficher(
      tester,
      charger: (_) async {
        if (essais++ == 0) throw erreurServeur('not-found');
        return trajetExemple;
      },
    );
    await tester.pump();
    expect(find.text('Trajet introuvable.'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Youssef'), findsOneWidget);
  });

  testWidgets('Badge et bloc des étoiles en verre', (tester) async {
    await afficher(tester);

    for (final texte in ['TRAJET TERMINÉ', 'Touchez une étoile pour noter']) {
      expect(
        find.ancestor(
          of: find.text(texte),
          matching: find.byType(VerreLiquide),
        ),
        findsOneWidget,
      );
    }
  });
}
