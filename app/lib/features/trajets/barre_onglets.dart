// Responsable : Dev B (Mouhamed Ali)
// Barre du bas, selon le mode choisi sur l'Accueil :
//   Chercher (passager)   → Accueil · Offres   · Profil
//   Publier  (conducteur) → Accueil · Demandes · Profil
// Au changement de mode, l'onglet qui part rétrécit et s'efface pendant que l'autre apparaît ;
// les trois onglets restent répartis sur toute la largeur (recentrés en douceur).
// Forme : pilule de verre liquide flottante, icônes seules ; l'onglet actif est un cercle de verre clair.
import 'package:flutter/material.dart';

import '../../core/i18n/langue.dart';
import '../../core/theme/app_theme.dart';
import 'mode_app.dart';
import '../../core/widgets/verre_liquide.dart';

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

/// Barre « pilule » flottante : marge autour, puis marge intérieure avant les onglets.
const margeBarre = 16.0;
const margeInterieureBarre = 8.0;
const _hauteurBarre = 64.0;

/// Onglet actif : pilule de verre clair, plus large que haute.
const largeurPiluleActive = 84.0;
const hauteurPiluleActive = 44.0;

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
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          margeBarre,
          4,
          margeBarre,
          margeBarre,
        ),
        // Pilule en verre liquide aux bouts arrondis ; seulement des icônes.
        child: VerreLiquide(
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          child: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              height: _hauteurBarre,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: margeInterieureBarre,
                ),
                child: AnimatedBuilder(
                  animation: _courbe,
                  builder: (context, _) => Row(
                    children: [
                      for (final o in _onglets)
                        if (_presence(o, _courbe.value) > 0.001)
                          Expanded(
                            // Largeurs proportionnelles : la somme fait toujours 3 onglets pleins.
                            flex: (_presence(o, _courbe.value) * 1000)
                                .round()
                                .clamp(1, 1000),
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
    // Pas de texte visible : le nom de l'onglet est lu par TalkBack (et affiché au appui long).
    return Semantics(
      button: true,
      selected: actif,
      label: tr(onglet.label),
      excludeSemantics: true,
      child: Tooltip(
        message: tr(onglet.label),
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: presence > 0.5 ? onTap : null,
          radius: largeurPiluleActive / 2 + 4,
          splashColor: CargoColors.text.withValues(alpha: 0.12),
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
                    width: largeurPiluleActive + 12,
                    child: Center(
                      // Onglet actif : pilule de verre clair, icône claire.
                      child: SizedBox(
                        key: Key('pilule-${onglet.cle}'),
                        width: largeurPiluleActive,
                        height: hauteurPiluleActive,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: AnimatedSwitcher(
                                duration: _dureeSelection,
                                child: actif
                                    ? const VerreLiquide(
                                        teinte: TeinteVerre.clair,
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(999),
                                        ),
                                        child: SizedBox.expand(),
                                      )
                                    : const SizedBox.expand(),
                              ),
                            ),
                            Icon(
                              actif ? onglet.iconeActive : onglet.icone,
                              color: actif
                                  ? CargoColors.text
                                  : CargoColors.text2,
                              size: 24,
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
        ),
      ),
    );
  }
}
