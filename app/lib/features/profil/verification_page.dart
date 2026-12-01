// Responsable : Dev A (Adem)
// Écran : Vérification conducteur (maquette semaine 3 « verify »).
// Photos recto/verso de la CIN et du permis → Storage privé → compte vérifié.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import 'verification_service.dart';

/// Demande une photo à l'utilisateur ; null s'il annule.
typedef ChoisirPhoto = Future<Uint8List?> Function(BuildContext context);

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key, this.service, this.choisirPhoto});

  /// Injectables pour les tests.
  final VerificationService? service;
  final ChoisirPhoto? choisirPhoto;

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _photos = <PieceDoc, Uint8List>{};
  bool _envoi = false;

  bool get _complet => _photos.length == PieceDoc.values.length;

  Future<void> _choisir(PieceDoc piece) async {
    final bytes = await (widget.choisirPhoto ?? choisirPhotoAppareil)(context);
    if (bytes == null || !mounted) return;
    setState(() => _photos[piece] = bytes);
  }

  Future<void> _valider() async {
    setState(() => _envoi = true);
    try {
      await (widget.service ?? VerificationServiceFirebase()).envoyer(
        Map.of(_photos),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Documents envoyés : votre identité est vérifiée.')),
          backgroundColor: CargoColors.surface2,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go(Routes.profil);
      }
    } on VerificationException catch (e) {
      _message(e.message);
    } catch (_) {
      _message(tr('Envoi impossible. Réessayez.'));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  void _message(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texte),
          backgroundColor: CargoColors.surface2,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _retour() {
    if (context.canPop()) {
      context.pop(false);
    } else {
      context.go(Routes.profil);
    }
  }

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
        title: Text(
          tr('Vérification conducteur'),
          style: CargoTheme.display(20),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: tr('Pour la sécurité des passagers, ajoutez votre '),
                  ),
                  TextSpan(
                    text: tr('CIN'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: CargoColors.text,
                    ),
                  ),
                  TextSpan(text: tr(' et votre ')),
                  TextSpan(
                    text: tr('permis de conduire'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: CargoColors.text,
                    ),
                  ),
                  TextSpan(
                    text: tr(
                      '. Cette étape n\'est demandée qu\'une seule fois.',
                    ),
                  ),
                ],
              ),
              style: TextStyle(
                color: CargoColors.text2,
                fontSize: 16,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            _CarteDocument(
              titre: tr('Carte d\'identité (CIN)'),
              icone: Icons.badge_outlined,
              recto: PieceDoc.cinRecto,
              verso: PieceDoc.cinVerso,
              nomCourt: 'de la CIN',
              photos: _photos,
              onChoisir: _envoi ? null : _choisir,
            ),
            const SizedBox(height: 16),
            _CarteDocument(
              titre: tr('Permis de conduire'),
              icone: Icons.directions_car_outlined,
              recto: PieceDoc.permisRecto,
              verso: PieceDoc.permisVerso,
              nomCourt: 'du permis',
              photos: _photos,
              onChoisir: _envoi ? null : _choisir,
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: CargoColors.muted,
                  size: 22,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(
                      'Vos documents restent privés et ne sont jamais visibles par les autres utilisateurs.',
                    ),
                    style: TextStyle(
                      color: CargoColors.muted,
                      fontSize: 14.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            CargoButton(
              label: tr('Valider mes documents'),
              loading: _envoi,
              onPressed: _complet ? _valider : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteDocument extends StatelessWidget {
  const _CarteDocument({
    required this.titre,
    required this.icone,
    required this.recto,
    required this.verso,
    required this.nomCourt,
    required this.photos,
    required this.onChoisir,
  });

  final String titre;
  final IconData icone;
  final PieceDoc recto;
  final PieceDoc verso;
  final String nomCourt; // « de la CIN » / « du permis »
  final Map<PieceDoc, Uint8List> photos;
  final ValueChanged<PieceDoc>? onChoisir;

  @override
  Widget build(BuildContext context) {
    final n = [recto, verso].where(photos.containsKey).length;
    final fini = n == 2;
    final choisir = onChoisir;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: CargoColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: n == 1 ? const Color(0x662FE07A) : CargoColors.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icone, color: CargoColors.go, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  titre,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: fini ? const Color(0x222FE07A) : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                  border: fini ? null : Border.all(color: CargoColors.line),
                ),
                child: fini
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tr('Ajoutée'),
                            style: TextStyle(
                              color: CargoColors.go,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: CargoColors.go,
                          ),
                        ],
                      )
                    : Text(
                        '$n / 2',
                        style: const TextStyle(
                          color: CargoColors.text2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Emplacement(
                  face: 'recto',
                  semantique: tr('Photo du recto {doc}', {'doc': tr(nomCourt)}),
                  photo: photos[recto],
                  onTap: choisir == null ? null : () => choisir(recto),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Emplacement(
                  face: 'verso',
                  semantique: tr('Photo du verso {doc}', {'doc': tr(nomCourt)}),
                  photo: photos[verso],
                  onTap: choisir == null ? null : () => choisir(verso),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Emplacement extends StatelessWidget {
  const _Emplacement({
    required this.face,
    required this.semantique,
    required this.photo,
    required this.onTap,
  });

  final String face; // « recto » / « verso »
  final String semantique;
  final Uint8List? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final image = photo;
    final titre = tr(face == 'recto' ? 'Recto' : 'Verso');
    return Semantics(
      button: true,
      label: semantique,
      value: image != null ? tr('ajoutée') : tr('à ajouter'),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: 1.45,
          child: image != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(
                        image,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0xCC000000)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              titre,
                              style: const TextStyle(
                                color: CargoColors.go,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: CargoColors.go,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : CustomPaint(
                  painter: _BordPointille(),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.photo_camera_outlined,
                          color: CargoColors.go,
                          size: 30,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            face == 'recto'
                                ? 'Photo du recto'
                                : 'Photo du verso',
                          ),
                          style: const TextStyle(
                            color: CargoColors.text2,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Bordure en pointillés verts (emplacement vide), comme sur la maquette.
class _BordPointille extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(18),
    );
    canvas.drawRRect(rrect, Paint()..color = const Color(0xFF14201A));
    final trait = Paint()
      ..color = CargoColors.go
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final chemin = Path()..addRRect(rrect.deflate(1));
    for (final m in chemin.computeMetrics()) {
      for (double d = 0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 5), trait);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Implémentation réelle : appareil photo ou galerie (image réduite pour l'envoi).
Future<Uint8List?> choisirPhotoAppareil(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: CargoColors.surface,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(
              Icons.photo_camera_outlined,
              color: CargoColors.go,
            ),
            title: Text(tr('Prendre une photo')),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(
              Icons.photo_library_outlined,
              color: CargoColors.go,
            ),
            title: Text(tr('Choisir dans la galerie')),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (source == null) return null;
  final fichier = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1600,
    imageQuality: 80,
  );
  return fichier?.readAsBytes();
}
