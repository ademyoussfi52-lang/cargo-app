// Responsable : Dev B (Mouhamed Ali)
// Crédit obligatoire d'OpenStreetMap (licence de la carte) : affiché en entier au démarrage,
// puis réduit en une petite icône ⓘ ; la toucher le réaffiche quelques secondes.
import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/verre_liquide.dart';

/// Source de la carte (marque, non traduite).
const _source = 'OpenStreetMap';

/// Temps pendant lequel le crédit reste affiché en entier.
const dureeCreditVisible = Duration(seconds: 5);

/// Diamètre de la petite icône ⓘ (discrète sur la carte).
const tailleIconeCredit = 18.0;

class CreditCarte extends StatefulWidget {
  const CreditCarte({super.key});

  @override
  State<CreditCarte> createState() => _CreditCarteState();
}

class _CreditCarteState extends State<CreditCarte> {
  bool _ouvert = true;
  Timer? _minuteur;

  @override
  void initState() {
    super.initState();
    _programmerFermeture();
  }

  void _programmerFermeture() {
    _minuteur?.cancel();
    _minuteur = Timer(dureeCreditVisible, () {
      if (mounted) setState(() => _ouvert = false);
    });
  }

  void _ouvrir() {
    setState(() => _ouvert = true);
    _programmerFermeture();
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VerreLiquide(
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      ombre: false,
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: _ouvert
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Text(
                    '© $_source', // nom de marque : identique dans toutes les langues
                    style: TextStyle(fontSize: 12, color: CargoColors.text),
                  ),
                )
              : IconButton(
                  tooltip: tr('Crédits de la carte'),
                  onPressed: _ouvrir,
                  padding: EdgeInsets.zero,
                  // Sans cela, Flutter agrandit la zone à 48 px et le cercle de verre avec.
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: tailleIconeCredit,
                    height: tailleIconeCredit,
                  ),
                  icon: const Icon(
                    Icons.info_outline,
                    size: 10,
                    color: CargoColors.text,
                  ),
                ),
        ),
      ),
    );
  }
}
