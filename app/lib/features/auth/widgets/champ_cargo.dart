// Responsable : Dev A (Adem)
// Champ de saisie des maquettes : pastille d'état, libellé en petites capitales, erreur sous le champ.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/i18n/langue.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/verre_liquide.dart';

class ChampCargo extends StatefulWidget {
  const ChampCargo({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.hint,
    this.prefixe,
    this.motDePasse = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String? hint;
  final String? prefixe; // ex. « +216 »
  final bool motDePasse;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onSubmitted;

  @override
  State<ChampCargo> createState() => _ChampCargoState();
}

class _ChampCargoState extends State<ChampCargo> {
  final _focus = FocusNode();
  bool _masque = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller.text,
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (field) {
        final erreur = field.errorText;
        final actif = _focus.hasFocus;
        final couleurPastille = erreur != null
            ? CargoColors.danger
            : (actif || widget.controller.text.isNotEmpty)
            ? CargoColors.go
            : CargoColors.muted;
        // Bord du verre : rouge si erreur, vert pendant la saisie, sinon reflet blanc.
        final Color? couleurBord = erreur != null
            ? CargoColors.danger
            : (actif ? CargoColors.go : null);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _focus.requestFocus,
              // Bloc de verre, comme Départ / Arrivée sur l'Accueil.
              child: VerreLiquide(
                borderRadius: const BorderRadius.all(Radius.circular(22)),
                couleurBord: couleurBord,
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: couleurPastille,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.label.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.8,
                                fontWeight: FontWeight.w500,
                                color: CargoColors.text,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Un numéro (+216 …) se lit de gauche à droite, même en arabe.
                            Directionality(
                              textDirection: widget.prefixe != null
                                  ? TextDirection.ltr
                                  : Directionality.of(context),
                              child: Row(
                                children: [
                                  if (widget.prefixe != null) ...[
                                    Text(
                                      widget.prefixe!,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        color: CargoColors.text,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Expanded(
                                    child: TextField(
                                      controller: widget.controller,
                                      focusNode: _focus,
                                      obscureText: widget.motDePasse && _masque,
                                      keyboardType: widget.keyboardType,
                                      textInputAction: widget.textInputAction,
                                      autofillHints: widget.autofillHints,
                                      inputFormatters: widget.inputFormatters,
                                      textCapitalization:
                                          widget.textCapitalization,
                                      cursorColor: CargoColors.go,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        color: CargoColors.text,
                                      ),
                                      onChanged: field.didChange,
                                      onSubmitted: widget.onSubmitted,
                                      // Pas de bordure ni de fond : c'est le conteneur autour qui dessine le champ
                                      // (le thème global en ajouterait sinon).
                                      decoration: InputDecoration(
                                        isCollapsed: true,
                                        filled: false,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        errorBorder: InputBorder.none,
                                        disabledBorder: InputBorder.none,
                                        hintText: widget.hint,
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF4A545E),
                                          fontSize: 19,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.motDePasse)
                        // ExcludeFocus : la touche « Suivant » du clavier doit aller au champ suivant,
                        // pas sur ce bouton.
                        ExcludeFocus(
                          child: IconButton(
                            tooltip: _masque
                                ? tr('Afficher le mot de passe')
                                : tr('Masquer le mot de passe'),
                            onPressed: () => setState(() => _masque = !_masque),
                            icon: Icon(
                              _masque
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: CargoColors.muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 160),
              child: erreur == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          erreur,
                          style: const TextStyle(
                            color: CargoColors.danger,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
