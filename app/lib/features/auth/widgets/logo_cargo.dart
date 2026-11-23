// Responsable : Dev A (Adem) — logo texte « CarGo » (Car blanc, Go vert).
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class LogoCargo extends StatelessWidget {
  const LogoCargo({super.key, this.taille = 48});
  final double taille;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'CarGo',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Car',
              style: CargoTheme.display(taille)
                  .copyWith(fontWeight: FontWeight.w900, height: 1),
            ),
            TextSpan(
              text: 'Go',
              style: CargoTheme.display(
                taille,
                color: CargoColors.go,
              ).copyWith(fontWeight: FontWeight.w900, height: 1),
            ),
          ],
        ),
      ),
    );
  }
}
