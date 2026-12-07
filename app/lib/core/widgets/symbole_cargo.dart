// Symbole CarGo « C en virage » : la lettre C dessinée comme une route (ligne pointillée au milieu),
// avec le point bleu d'arrivée dans le bout bas du C. Même dessin que docs/logo/symbole-cargo.svg.
// FICHIER PARTAGÉ — utilisable partout dans l'app (écran vide, en-têtes…).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SymboleCargo extends StatelessWidget {
  const SymboleCargo({super.key, this.taille = 48, this.opacite = 1});

  /// Côté du carré qui contient le symbole.
  final double taille;

  /// 1 = couleurs pleines ; plus bas pour un symbole discret (ex. écran vide).
  final double opacite;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: taille,
        child: CustomPaint(painter: _PeintreSymbole(opacite)),
      ),
    );
  }
}

/// Dessine dans un carré de 100 × 100 unités, mis à l'échelle.
class _PeintreSymbole extends CustomPainter {
  _PeintreSymbole(this.opacite);
  final double opacite;

  @override
  void paint(Canvas canvas, Size size) {
    final echelle = size.shortestSide / 100;
    canvas.save();
    canvas.scale(echelle);
    // Calque : l'opacité s'applique au symbole entier et les pointillés y sont de vrais trous.
    canvas.saveLayer(
      const Rect.fromLTWH(0, 0, 100, 100),
      Paint()..color = Colors.white.withValues(alpha: opacite),
    );

    // La route en C : arc de rayon 31 autour de (50, 50), ouvert à droite.
    final route = Path()
      ..moveTo(71, 27)
      ..arcToPoint(
        const Offset(71, 73),
        radius: const Radius.circular(31),
        largeArc: true,
        clockwise: false,
      );
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round
        ..color = CargoColors.go,
    );

    // Ligne de route pointillée (tirets de 6, espaces de 7), découpée dans le vert.
    final tirets = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.dstOut;
    for (final mesure in route.computeMetrics()) {
      for (double d = 0; d < mesure.length; d += 13) {
        canvas.drawPath(
          mesure.extractPath(d, math.min(d + 6, mesure.length)),
          tirets,
        );
      }
    }

    // Le point bleu d'arrivée, dans le bout bas du C.
    canvas.drawCircle(
      const Offset(71, 73),
      5.5,
      Paint()..color = CargoColors.blue,
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PeintreSymbole ancien) => ancien.opacite != opacite;
}
