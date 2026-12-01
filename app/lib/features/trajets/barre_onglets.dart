// Responsable : Dev B (Mouhamed Ali)
// Barre du bas, selon le mode choisi sur l'Accueil :
//   Chercher (passager)   → Accueil · Offres   · Profil
//   Publier  (conducteur) → Accueil · Demandes · Profil
// Au changement de mode, l'onglet qui part rétrécit et s'efface pendant que l'autre apparaît ;
// les trois onglets restent répartis sur toute la largeur (recentrés en douceur).
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import 'mode_app.dart';

/// Onglet de la barre. [branche] = position de la page dans le routeur (StatefulShellRoute).
class _Onglet {
  const _Onglet(
    this.branche,
    this.cle,
    this.label,
    this.icone,
    this.iconeActive,
  );
  final int branche;
  final String cle;
  final String label;
  final IconData icone;
  final IconData iconeActive;
}

const _onglets = [
  _Onglet(0, 'accueil', 'Accueil', Icons.home_outlined, Icons.home_rounded),
  _Onglet(
    1,
    'offres',
    'Offres',
    Icons.list_alt_outlined,
    Icons.list_alt_rounded,
  ),
  _Onglet(
    2,
    'demandes',
    'Demandes',
    Icons.chat_bubble_outline,
    Icons.chat_bubble_rounded,
  ),
  _Onglet(3, 'profil', 'Profil', Icons.person_outline, Icons.person_rounded),
];

const _dureeMode = Duration(milliseconds: 450);
const _dureeSelection = Duration(milliseconds: 220);

class BarreOnglets extends StatefulWidget {
  const BarreOnglets({
    super.key,
    required this.indexActif,
    required this.onChoisir,
    this.mode,
  });

  /// Branche du routeur affichée en ce moment.
  final int indexActif;

  /// Appelé avec le numéro de branche de l'onglet touché.
  final ValueChanged<int> onChoisir;

  /// Mode Chercher / Publier (par défaut : [modeApp]). Injectable pour les tests.
  final ValueNotifier<ModeAccueil>? mode;

  @override
  State<BarreOnglets> createState() => _BarreOngletsState();
}

class _BarreOngletsState extends State<BarreOnglets>
    with SingleTickerProviderStateMixin {
  /// 0 = Chercher, 1 = Publier ; valeurs intermédiaires pendant l'animation.
  late final AnimationController _publier;
  late final Animation<double> _courbe;

  ValueNotifier<ModeAccueil> get _mode => widget.mode ?? modeApp;

  @override
  void initState() {
    super.initState();
    _publier = AnimationController(
      vsync: this,
      duration: _dureeMode,
      value: _mode.value == ModeAccueil.publier ? 1 : 0,
    );
    _courbe = CurvedAnimation(parent: _publier, curve: Curves.easeInOutCubic);
    _mode.addListener(_modeChange);
  }

  @override
  void didUpdateWidget(BarreOnglets ancien) {
    super.didUpdateWidget(ancien);
    final avant = ancien.mode ?? modeApp;
    if (avant != _mode) {
      avant.removeListener(_modeChange);
      _mode.addListener(_modeChange);
      _modeChange();
    }
  }

  void _modeChange() => _mode.value == ModeAccueil.publier
      ? _publier.forward()
      : _publier.reverse();

  @override
  void dispose() {
    _mode.removeListener(_modeChange);
    _publier.dispose();
    super.dispose();
  }

  /// Part de largeur de chaque onglet (1 = visible, 0 = caché).
  double _presence(_Onglet o, double publier) => switch (o.branche) {
    1 => 1 - publier, // Offres : passager seulement
    2 => publier, // Demandes : conducteur seulement
    _ => 1,
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CargoColors.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: AnimatedBuilder(
            animation: _courbe,
            builder: (context, _) => Row(
              children: [
                for (final o in _onglets)
                  if (_presence(o, _courbe.value) > 0.001)
                    Expanded(
                      // Largeurs proportionnelles : la somme fait toujours 3 onglets pleins.
                      flex: (_presence(o, _courbe.value) * 1000).round().clamp(
                        1,
                        1000,
                      ),
                      child: _BoutonOnglet(
                        key: Key('onglet-${o.cle}'),
                        onglet: o,
                        presence: _presence(o, _courbe.value),
                        actif: o.branche == widget.indexActif,
                        onTap: () => widget.onChoisir(o.branche),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoutonOnglet extends StatelessWidget {
  const _BoutonOnglet({
    super.key,
    required this.onglet,
    required this.presence,
    required this.actif,
    required this.onTap,
  });
  final _Onglet onglet;
  final double presence;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: actif,
        child: InkWell(
          onTap: presence > 0.5 ? onTap : null,
          splashColor: CargoColors.go.withValues(alpha: 0.12),
          highlightColor: Colors.transparent,
          // L'onglet qui part garde sa taille, rétrécit et s'efface ; sa place se referme.
          child: ClipRect(
            child: OverflowBox(
              minWidth: 0,
              maxWidth: double.infinity,
              child: Opacity(
                opacity: Curves.easeIn.transform(presence),
                child: Transform.scale(
                  scale: 0.6 + 0.4 * presence,
                  child: SizedBox(
                    width: 96,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: _dureeSelection,
                          curve: Curves.easeOut,
                          width: actif ? 60 : 44,
                          height: 32,
                          decoration: BoxDecoration(
                            color: actif
                                ? CargoColors.go.withValues(alpha: 0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            actif ? onglet.iconeActive : onglet.icone,
                            color: actif ? CargoColors.go : CargoColors.text2,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: _dureeSelection,
                          style: TextStyle(
                            fontSize: 12,
                            color: actif ? CargoColors.text : CargoColors.muted,
                            fontWeight: actif
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                          child: Text(tr(onglet.label), maxLines: 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
