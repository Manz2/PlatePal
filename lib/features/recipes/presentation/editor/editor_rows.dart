import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../domain/recipe_draft.dart';

/// Zutat mit Name und Menge nebeneinander, direkt bearbeitbar.
class IngredientRow extends StatefulWidget {
  const IngredientRow({
    required this.index,
    required this.row,
    required this.focus,
    required this.onFocused,
    required this.onChanged,
    required this.onRemove,
    required this.onSubmitted,
    this.error,
    this.hasError = false,
    super.key,
  });

  final int index;
  final IngredientDraft row;

  /// Setzt den Cursor in den Namen; danach meldet sich [onFocused].
  final bool focus;
  final VoidCallback onFocused;
  final void Function({String? name, String? amount}) onChanged;
  final VoidCallback onRemove;

  /// Enter in der Menge.
  final VoidCallback onSubmitted;

  /// Fehlertext unter der Zeile.
  final String? error;
  final bool hasError;

  @override
  State<IngredientRow> createState() => _IngredientRowState();
}

class _IngredientRowState extends State<IngredientRow> {
  late final _name = TextEditingController(text: widget.row.name);
  late final _amount = TextEditingController(text: widget.row.amount);
  final _nameFocus = FocusNode();
  final _amountFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusIfAsked(
      wanted: widget.focus,
      node: _nameFocus,
      done: widget.onFocused,
    );
  }

  @override
  void didUpdateWidget(IngredientRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _focusIfAsked(
      wanted: widget.focus && !oldWidget.focus,
      node: _nameFocus,
      done: widget.onFocused,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _nameFocus.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _RowFrame(
      index: widget.index,
      uncertain: widget.row.uncertain,
      error: widget.error,
      hasError: widget.hasError || widget.error != null,
      removeLabel: l10n.editorRemoveIngredient(widget.index + 1),
      onRemove: widget.onRemove,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: _BareField(
              label: l10n.editorIngredientName(widget.index + 1),
              hint: l10n.editorIngredient,
              controller: _name,
              focusNode: _nameFocus,
              onChanged: (text) => widget.onChanged(name: text),
              onEnter: _amountFocus.requestFocus,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _BareField(
              label: l10n.editorAmount,
              hint: l10n.editorAmount,
              controller: _amount,
              focusNode: _amountFocus,
              alignEnd: true,
              onChanged: (text) => widget.onChanged(amount: text),
              onEnter: widget.onSubmitted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Schritt mit Nummer und mehrzeiligem Text.
class StepRow extends StatefulWidget {
  const StepRow({
    required this.index,
    required this.row,
    required this.focus,
    required this.onFocused,
    required this.onChanged,
    required this.onRemove,
    this.hasError = false,
    super.key,
  });

  final int index;
  final StepDraft row;
  final bool focus;
  final VoidCallback onFocused;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;
  final bool hasError;

  @override
  State<StepRow> createState() => _StepRowState();
}

class _StepRowState extends State<StepRow> {
  late final _text = TextEditingController(text: widget.row.text);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusIfAsked(wanted: widget.focus, node: _focus, done: widget.onFocused);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _RowFrame(
      index: widget.index,
      uncertain: widget.row.uncertain,
      hasError: widget.hasError,
      removeLabel: l10n.editorRemoveStep(widget.index + 1),
      onRemove: widget.onRemove,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, right: 12),
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: MediaQuery.textScalerOf(context).scale(14),
                ),
                child: Text(
                  '${widget.index + 1}',
                  style: AppText.section().copyWith(
                    // Auf gelbem Grund trägt nur Schwarz genug Kontrast.
                    color: widget.row.uncertain
                        ? null
                        : AppPalette.of(context).danger,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _BareField(
              label: l10n.editorStepName(widget.index + 1),
              hint: l10n.editorStep,
              controller: _text,
              focusNode: _focus,
              onChanged: widget.onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// Fokus erst nach dem Bild setzen: Vorher hängt das Feld noch nicht im Baum.
void _focusIfAsked({
  required bool wanted,
  required FocusNode node,
  required VoidCallback done,
}) {
  if (!wanted) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (node.context == null) return;
    node.requestFocus();
    done();
  });
}

/// Griff links, Inhalt, Entfernen rechts und die Linie darunter.
class _RowFrame extends StatelessWidget {
  const _RowFrame({
    required this.index,
    required this.uncertain,
    required this.hasError,
    required this.removeLabel,
    required this.onRemove,
    required this.child,
    this.error,
  });

  final int index;
  final bool uncertain;
  final bool hasError;
  final String? error;
  final String removeLabel;
  final VoidCallback onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final tone = uncertain ? AppPalette.mustard : palette.page;
    return Padding(
      padding: EdgeInsets.fromLTRB(10, uncertain ? 4 : 0, 10, 0),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: tone.foreground),
        child: IconTheme.merge(
          data: IconThemeData(color: tone.foreground),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: hasError
                    ? BoxDecoration(
                        border: Border.all(color: palette.danger, width: 3),
                        borderRadius: BorderRadius.circular(27),
                      )
                    : uncertain
                    ? BoxDecoration(
                        color: tone.background,
                        borderRadius: BorderRadius.circular(20),
                      )
                    : const BoxDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (uncertain)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(48, 10, 48, 0),
                        child: Text(
                          l10n.editorUncertain,
                          style: AppText.label.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: Semantics(
                            label: l10n.editorMove,
                            child: const SizedBox(
                              width: 48,
                              height: 52,
                              child: Center(
                                child: AppIcon(AppIcons.drag, size: 20),
                              ),
                            ),
                          ),
                        ),
                        Expanded(child: child),
                        Semantics(
                          button: true,
                          label: removeLabel,
                          child: InkResponse(
                            onTap: onRemove,
                            radius: 24,
                            child: const SizedBox(
                              width: 48,
                              height: 52,
                              child: Center(
                                child: AppIcon(AppIcons.close, size: 18),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (error case final error?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      style: AppText.label.copyWith(color: palette.danger),
                    ),
                  ),
                )
              else if (!hasError && !uncertain)
                Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: palette.field,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Textfeld ohne Rahmen; lange Texte brechen um.
class _BareField extends StatelessWidget {
  const _BareField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.onEnter,
    this.alignEnd = false,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  /// Einzeiliger Inhalt: Enter springt weiter. `null` erlaubt Absätze.
  final VoidCallback? onEnter;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color!;
    final style = TextStyle(
      fontSize: 18,
      height: 1.3,
      color: color,
      fontWeight: alignEnd ? FontWeight.w700 : FontWeight.w400,
    );
    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onEditingComplete: onEnter,
        maxLines: null,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        keyboardType: onEnter == null
            ? TextInputType.multiline
            : TextInputType.text,
        textInputAction: onEnter == null
            ? TextInputAction.newline
            : TextInputAction.next,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          if (onEnter != null) FilteringTextInputFormatter.singleLineFormatter,
        ],
        style: style,
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          hintText: hint,
          hintStyle: style.copyWith(color: color.withValues(alpha: 0.6)),
        ),
      ),
    );
  }
}
