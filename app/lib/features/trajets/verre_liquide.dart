// Style « verre liquide » : surface translucide (floutée quand quelque chose passe derrière),
// reflet clair en haut, bord lumineux et ombre douce.
// Responsable : Dev B (Mouhamed Ali) — utilisé par les écrans du module trajets.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Blancs translucides des éléments posés sur le verre (champs, tuiles, sélecteurs).
class VerreCouleurs {
  static const champ = Color(0x0FFFFFFF); // blanc 6 %
  static const bord = Color(0x29FFFFFF); // blanc 16 %
  static const actif = Color(0x3DFFFFFF); // blanc 24 % : segment choisi
  static const poignee = Color(0x47FFFFFF); // blanc 28 % : poignée de la fiche
  static const separateur = Color(0x1AFFFFFF); // blanc 10 %

  /// Sélecteur en pilule de verre (Chercher / Publier, Toutes / Pour mon trajet).
  static ButtonStyle get selecteur => SegmentedButton.styleFrom(
    backgroundColor: champ,
    foregroundColor: CargoColors.text2,
    selectedBackgroundColor: actif,
    selectedForegroundColor: CargoColors.text,
    side: const BorderSide(color: bord),
    shape: const StadiumBorder(),
  );
}

/// Bouton principal en verre vert brillant (pilule).
class BoutonVerre extends StatelessWidget {
  const BoutonVerre({super.key, required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        backgroundColor: Colors.transparent,
        disabledBackgroundColor: Colors.transparent,
        foregroundColor: CargoColors.goDark,
        disabledForegroundColor: CargoColors.goDark,
        backgroundBuilder: (context, states, child) => Opacity(
          opacity: states.contains(WidgetState.disabled) ? 0.5 : 1,
          child: VerreLiquide(
            teinte: TeinteVerre.vert,
            borderRadius: const BorderRadius.all(Radius.circular(999)),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Teinte du verre.
enum TeinteVerre {
  /// Panneaux, cartes, barre du bas.
  sombre,

  /// Élément actif (onglet choisi).
  clair,

  /// Bouton principal (vert CarGo).
  vert,
}

/// Surface en verre liquide autour de [child].
class VerreLiquide extends StatelessWidget {
  const VerreLiquide({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.teinte = TeinteVerre.sombre,
    this.flou = 0,
    this.couleurBord,
    this.ombre = true,
    this.padding,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final TeinteVerre teinte;

  /// Flou de ce qui passe derrière (ex. la carte). 0 sur un fond uni : inutile et coûteux.
  final double flou;

  /// Bord de couleur (ex. vert pour « Votre offre ») à la place du reflet blanc.
  final Color? couleurBord;

  /// Ombre portée autour du verre (jamais dessous : le verre reste transparent).
  final bool ombre;

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    Widget verre = CustomPaint(
      painter: _FondVerre(teinte, borderRadius, flou > 0),
      foregroundPainter: _BordVerre(teinte, borderRadius, couleurBord),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
    if (flou > 0) {
      verre = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: flou, sigmaY: flou),
          child: verre,
        ),
      );
    }
    if (!ombre) return verre;
    return CustomPaint(
      painter: _OmbreVerre(teinte, borderRadius),
      child: verre,
    );
  }
}

class _FondVerre extends CustomPainter {
  const _FondVerre(this.teinte, this.borderRadius, this.flou);
  final TeinteVerre teinte;
  final BorderRadius borderRadius;
  final bool flou;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    LinearGradient degrade(List<Color> c) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: c,
    );
    switch (teinte) {
      case TeinteVerre.sombre:
        // Plus transparent quand le fond est flouté (carte), plus dense sur fond noir uni.
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = flou ? const Color(0xDB090B0F) : const Color(0xE6111419),
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = degrade(const [Color(0x1AFFFFFF), Color(0x08FFFFFF)])
                .createShader(rect),
        );
        // Reflet en haut à gauche.
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.7, -1),
              radius: 1.2,
              colors: [Color(0x29FFFFFF), Color(0x00FFFFFF)],
            ).createShader(rect),
        );
      case TeinteVerre.clair:
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = degrade(const [Color(0x4DFFFFFF), Color(0x1FFFFFFF)])
                .createShader(rect),
        );
      case TeinteVerre.vert:
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = degrade(const [Color(0xFA7CF2AE), Color(0xE02FE07A)])
                .createShader(rect),
        );
    }
  }

  @override
  bool shouldRepaint(_FondVerre old) =>
      old.teinte != teinte ||
      old.borderRadius != borderRadius ||
      old.flou != flou;
}

/// Bord lumineux : clair en haut, presque invisible en bas.
class _BordVerre extends CustomPainter {
  const _BordVerre(this.teinte, this.borderRadius, this.couleur);
  final TeinteVerre teinte;
  final BorderRadius borderRadius;
  final Color? couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final largeur = couleur == null ? 1.0 : 1.5;
    final rrect = borderRadius.toRRect(rect).deflate(largeur / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = largeur;
    if (couleur != null) {
      paint.color = couleur!;
    } else {
      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: switch (teinte) {
          TeinteVerre.sombre => const [Color(0x52FFFFFF), Color(0x14FFFFFF)],
          TeinteVerre.clair => const [Color(0x99FFFFFF), Color(0x33FFFFFF)],
          TeinteVerre.vert => const [Color(0xB3FFFFFF), Color(0x40C8FFDC)],
        },
      ).createShader(rect);
    }
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_BordVerre old) =>
      old.teinte != teinte ||
      old.borderRadius != borderRadius ||
      old.couleur != couleur;
}

/// Ombre (ou halo vert) dessinée seulement à l'extérieur de la forme.
class _OmbreVerre extends CustomPainter {
  const _OmbreVerre(this.teinte, this.borderRadius);
  final TeinteVerre teinte;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final (couleur, flou, decalage) = switch (teinte) {
      TeinteVerre.sombre => (const Color(0x59000000), 16.0, 12.0),
      TeinteVerre.clair => (const Color(0x40000000), 6.0, 4.0),
      TeinteVerre.vert => (CargoColors.go.withValues(alpha: 0.3), 12.0, 8.0),
    };
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(flou * 4 + decalage))
        ..addRRect(rrect),
    );
    canvas.drawRRect(
      rrect.shift(Offset(0, decalage)),
      Paint()
        ..color = couleur
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, flou),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OmbreVerre old) =>
      old.teinte != teinte || old.borderRadius != borderRadius;
}
