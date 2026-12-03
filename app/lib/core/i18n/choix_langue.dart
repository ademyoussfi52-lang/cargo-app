// FICHIER PARTAGÉ — choix de la langue (fenêtre qui jaillit du bouton, bouton compact,
// ligne de réglage).
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/verre_liquide.dart';
import 'langue.dart';

/// « Pop élastique » : la fenêtre dépasse un peu sa taille puis se pose.
const _pop = Cubic(0.3, 1.6, 0.5, 1);

/// Ouvre la fenêtre « Langue » (verre liquide), qui jaillit du bouton touché
/// ([context] = celui du bouton), et applique le choix tout de suite.
Future<void> showChoixLangue(BuildContext context) {
  final ecran = MediaQuery.sizeOf(context);
  final bouton = context.findRenderObject() as RenderBox?;
  final origine = bouton != null && bouton.hasSize
      ? bouton.localToGlobal(bouton.size.center(Offset.zero))
      : ecran.center(Offset.zero);
  final depart = Alignment(
    (origine.dx / ecran.width * 2 - 1).clamp(-1.0, 1.0),
    (origine.dy / ecran.height * 2 - 1).clamp(-1.0, 1.0),
  );
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true, // toucher à côté ferme la fenêtre
    barrierLabel: tr('Langue'),
    barrierColor: Colors.black.withValues(alpha: 0.6),
    transitionDuration: const Duration(milliseconds: 480),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: anim,
        curve: const Interval(0, 0.2),
        reverseCurve: Curves.easeIn,
      ),
      child: ScaleTransition(
        alignment: depart,
        scale: CurvedAnimation(
          parent: anim,
          curve: _pop,
          reverseCurve: Curves.easeInCubic,
        ),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: VerreLiquide(
              flou: 22,
              borderRadius: const BorderRadius.all(Radius.circular(28)),
              child: Material(
                type: MaterialType.transparency,
                child: _ContenuLangue(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Titre, explication et les trois langues.
class _ContenuLangue extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Langue'), style: CargoTheme.display(24)),
          const SizedBox(height: 6),
          Text(
            tr("Choisissez la langue de l'application."),
            style: const TextStyle(color: CargoColors.text2, fontSize: 15),
          ),
          const SizedBox(height: 20),
          for (final l in Langue.values) ...[
            _OptionLangue(
              langue: l,
              choisie: l == langueApp.value,
              onTap: () {
                changerLangue(l);
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _OptionLangue extends StatelessWidget {
  const _OptionLangue({
    required this.langue,
    required this.choisie,
    required this.onTap,
  });
  final Langue langue;
  final bool choisie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: choisie,
      button: true,
      child: Material(
        color: choisie
            ? CargoColors.go.withValues(alpha: 0.10)
            : CargoColors.verreChamp,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: choisie ? CargoColors.go : CargoColors.verreBord,
            width: choisie ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('langue-${langue.code}'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: CargoColors.bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    langue.code.toUpperCase(),
                    style: const TextStyle(
                      color: CargoColors.go,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    langue.nom,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (choisie)
                  const Icon(Icons.check_circle_rounded, color: CargoColors.go),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Petit bouton « 🌐 Français » (ex. en haut de l'écran Connexion).
class BoutonLangue extends StatelessWidget {
  const BoutonLangue({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      key: const Key('bouton-langue'),
      onPressed: () => showChoixLangue(context),
      icon: const Icon(Icons.translate_rounded, size: 18),
      label: Text(langueApp.value.nom),
      style: TextButton.styleFrom(foregroundColor: CargoColors.text2),
    );
  }
}

/// Ligne de réglage « Langue · Français › » (ex. écran Profil).
class TuileLangue extends StatelessWidget {
  const TuileLangue({super.key});

  @override
  Widget build(BuildContext context) {
    return VerreLiquide(
      borderRadius: const BorderRadius.all(Radius.circular(22)),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          key: const Key('tuile-langue'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 4,
          ),
          leading: const Icon(Icons.translate_rounded, color: CargoColors.go),
          title: Text(
            tr('Langue'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                langueApp.value.nom,
                style: const TextStyle(color: CargoColors.text2, fontSize: 15),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: CargoColors.muted),
            ],
          ),
          onTap: () => showChoixLangue(context),
        ),
      ),
    );
  }
}

/// Reconstruit tout l'écran quand la langue change, pour que chaque tr('…')
/// soit relu (y compris les pages gardées en mémoire par la navigation).
class Retraduire extends StatefulWidget {
  const Retraduire({super.key, required this.child});
  final Widget child;

  @override
  State<Retraduire> createState() => _RetraduireState();
}

class _RetraduireState extends State<Retraduire> {
  @override
  void initState() {
    super.initState();
    langueApp.addListener(_toutReconstruire);
  }

  @override
  void dispose() {
    langueApp.removeListener(_toutReconstruire);
    super.dispose();
  }

  void _toutReconstruire() {
    void marquer(Element e) {
      e.markNeedsBuild();
      e.visitChildren(marquer);
    }

    (context as Element).visitChildren(marquer);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Enveloppe de toute l'app (MaterialApp.builder) :
/// - la mise en page reste de gauche à droite dans toutes les langues : en arabe,
///   seuls les textes changent, la barre du bas et les écrans ne s'inversent pas ;
/// - chaque tr('…') est relu quand la langue change (voir [Retraduire]).
Widget cadreLangue(BuildContext context, Widget? enfant) => Directionality(
  textDirection: TextDirection.ltr,
  child: Retraduire(child: enfant ?? const SizedBox()),
);
