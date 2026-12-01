// FICHIER PARTAGÉ — choix de la langue (fenêtre du bas, bouton compact, ligne de réglage).
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'langue.dart';

/// Ouvre la fenêtre « Langue » et applique le choix tout de suite.
Future<void> showChoixLangue(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: CargoColors.surface,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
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
      ),
    ),
  );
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
            : CargoColors.surface2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: choisie ? CargoColors.go : CargoColors.line,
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
    return Material(
      color: CargoColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: CargoColors.line),
      ),
      child: ListTile(
        key: const Key('tuile-langue'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
