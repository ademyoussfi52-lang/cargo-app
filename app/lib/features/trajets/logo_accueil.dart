// Responsable : Dev B (Mouhamed Ali)
// Petit logo CarGo en haut de l'Accueil, posé sur la carte sans fond.
// Un contour noir très fin sous les lettres le rend lisible sur une carte claire.
// Le logo lui-même reste celui de Dev A (LogoCargo) : on dessine seulement le contour dessous.
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../auth/widgets/logo_cargo.dart';

/// Épaisseur du contour noir des lettres (très fin).
const epaisseurContourLogo = 1.2;

class LogoAccueil extends StatelessWidget {
  const LogoAccueil({super.key, required this.taille});
  final double taille;

  /// Même police, taille et graisse que [LogoCargo], mais en trait noir (sans remplissage).
  TextStyle get _contour {
    final s = CargoTheme.display(taille)
        .copyWith(fontWeight: FontWeight.w900, height: 1);
    return TextStyle(
      fontFamily: s.fontFamily,
      fontFamilyFallback: s.fontFamilyFallback,
      fontSize: s.fontSize,
      fontWeight: s.fontWeight,
      fontStyle: s.fontStyle,
      letterSpacing: s.letterSpacing,
      height: s.height,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = epaisseurContourLogo
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.black,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Contour (dessous) : purement décoratif, ignoré par TalkBack.
        ExcludeSemantics(
          child: Text('CarGo', key: const Key('contour-logo'), style: _contour),
        ),
        LogoCargo(taille: taille),
      ],
    );
  }
}
