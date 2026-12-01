import 'dart:typed_data';

import 'package:cargo/features/profil/verification_page.dart';
import 'package:cargo/features/profil/verification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cargo/core/widgets/verre_liquide.dart';

/// PNG 1×1 valide (pour que Image.memory puisse l'afficher).
final _png = Uint8List.fromList([
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52, //
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0xF8,
  0xCF,
  0xC0,
  0xF0,
  0x1F,
  0x00,
  0x05,
  0x00,
  0x01,
  0xFF,
  0x89,
  0x99,
  0x3D,
  0x1D,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class FauxService implements VerificationService {
  Map<PieceDoc, Uint8List>? recu;
  Object? erreur;

  @override
  Future<void> envoyer(Map<PieceDoc, Uint8List> photos) async {
    if (erreur != null) throw erreur!;
    recu = Map.of(photos);
  }
}

Widget _app(Widget page) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('AVANT')),
      ),
      GoRoute(path: '/verif', builder: (_, _) => page),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

Future<void> _ouvrir(WidgetTester t, Widget page) async {
  await t.pumpWidget(_app(page));
  GoRouter.of(t.element(find.text('AVANT'))).push('/verif');
  await t.pumpAndSettle();
}

Future<void> _choisir(WidgetTester t, String libelle) async {
  await t.ensureVisible(find.bySemanticsLabel(libelle));
  await t.tap(find.bySemanticsLabel(libelle));
  await t.pumpAndSettle();
}

const _emplacements = [
  'Photo du recto de la CIN',
  'Photo du verso de la CIN',
  'Photo du recto du permis',
  'Photo du verso du permis',
];

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('bouton désactivé tant qu\'il manque une photo', (t) async {
    await _ouvrir(
      t,
      VerificationPage(service: FauxService(), choisirPhoto: (_) async => _png),
    );
    for (final e in _emplacements.take(3)) {
      await _choisir(t, e);
    }
    final bouton = t.widget<FilledButton>(
      find.ancestor(
        of: find.text('Valider mes documents'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(bouton.onPressed, isNull);
  });

  testWidgets('compteur « 1 / 2 » puis « Ajoutée » par document', (t) async {
    await _ouvrir(
      t,
      VerificationPage(service: FauxService(), choisirPhoto: (_) async => _png),
    );
    expect(find.text('0 / 2'), findsNWidgets(2));
    await _choisir(t, 'Photo du recto de la CIN');
    expect(find.text('1 / 2'), findsOneWidget);
    await _choisir(t, 'Photo du verso de la CIN');
    expect(find.text('Ajoutée'), findsOneWidget);
  });

  testWidgets('annuler le choix de photo ne remplit pas l\'emplacement', (
    t,
  ) async {
    await _ouvrir(
      t,
      VerificationPage(service: FauxService(), choisirPhoto: (_) async => null),
    );
    await _choisir(t, 'Photo du recto de la CIN');
    expect(find.text('0 / 2'), findsNWidgets(2));
  });

  testWidgets('4 photos → envoi des 4 pièces puis retour', (t) async {
    final service = FauxService();
    await _ouvrir(
      t,
      VerificationPage(service: service, choisirPhoto: (_) async => _png),
    );
    for (final e in _emplacements) {
      await _choisir(t, e);
    }
    await t.ensureVisible(find.text('Valider mes documents'));
    await t.tap(find.text('Valider mes documents'));
    await t.pumpAndSettle();
    expect(service.recu?.keys.toSet(), PieceDoc.values.toSet());
    expect(find.text('AVANT'), findsOneWidget); // revenu à l'écran précédent
  });

  testWidgets('erreur d\'envoi → message, on reste sur la page', (t) async {
    final service = FauxService()
      ..erreur = const VerificationException('Envoi impossible. Réessayez.');
    await _ouvrir(
      t,
      VerificationPage(service: service, choisirPhoto: (_) async => _png),
    );
    for (final e in _emplacements) {
      await _choisir(t, e);
    }
    await t.ensureVisible(find.text('Valider mes documents'));
    await t.tap(find.text('Valider mes documents'));
    await t.pumpAndSettle();
    expect(find.text('Envoi impossible. Réessayez.'), findsOneWidget);
    expect(find.text('Valider mes documents'), findsOneWidget);
  });

  test('chemins Storage privés par utilisateur', () {
    expect(
      PieceDoc.cinRecto.cheminStorage('uid42'),
      'documents/uid42/cinRecto.jpg',
    );
    expect(PieceDoc.permisVerso.cle, 'permisVerso');
  });

  testWidgets('cartes CIN et permis en verre', (t) async {
    await _ouvrir(
      t,
      VerificationPage(service: FauxService(), choisirPhoto: (_) async => _png),
    );

    for (final titre in ["Carte d'identité (CIN)", 'Permis de conduire']) {
      expect(
        find.ancestor(
          of: find.text(titre),
          matching: find.byType(VerreLiquide),
        ),
        findsOneWidget,
      );
    }
  });
}
