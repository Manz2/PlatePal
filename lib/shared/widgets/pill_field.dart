import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';
import '../app_text.dart';

/// Eingabefeld in Pillenform mit Beschriftung darüber und Fehler darunter.
class PillField extends StatelessWidget {
  const PillField({
    required this.label,
    this.controller,
    this.hint,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.autocorrect = true,
    this.enabled = true,
    this.onColor = false,
    this.maxLength,
    this.inputFormatters = const [],
    this.minLines = 1,
    this.maxLines = 1,
    this.suffix,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
    this.autofocus = false,
    this.inlineLabel = false,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// Fehlertext; färbt den Rand und wird vorgelesen.
  final String? error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final bool autocorrect;
  final bool enabled;

  /// Weißes Feld für farbige Seiten statt des grauen für neutrale.
  final bool onColor;
  final int? maxLength;
  final List<TextInputFormatter> inputFormatters;
  final int minLines;
  final int maxLines;
  final Widget? suffix;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Beschriftung links im Feld statt darüber (Anmeldeseite).
  final bool inlineLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tone = onColor
        ? const Tone(AppPalette.white, AppPalette.ink)
        : Tone(palette.field, palette.page.foreground);
    final ambient = DefaultTextStyle.of(context).style.color!;
    final errorColor = onColor ? ambient : palette.danger;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(maxLines > 1 ? 27 : 29),
      borderSide: width == 0
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    );
    final idle = error == null
        ? border(Colors.transparent, 0)
        : border(onColor ? AppPalette.ink : palette.danger, 3);
    final focused = border(
      error != null && !onColor
          ? palette.danger
          : (onColor ? AppPalette.ink : palette.page.foreground),
      3,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!inlineLabel) ...[
          ExcludeSemantics(child: Text(label, style: AppText.label)),
          const SizedBox(height: 6),
        ],
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            enabled: enabled,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            obscureText: obscureText,
            autocorrect: autocorrect,
            enableSuggestions: !obscureText,
            textCapitalization: textCapitalization,
            minLines: minLines,
            maxLines: maxLines,
            inputFormatters: [
              ...inputFormatters,
              if (maxLength case final max?) _LengthLimit(max),
            ],
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: tone.foreground,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: error != null && !onColor
                  ? palette.page.background
                  : tone.background,
              hintText: hint,
              hintStyle: TextStyle(
                color: tone.foreground.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
              contentPadding: EdgeInsets.fromLTRB(
                inlineLabel ? 0 : 22,
                17,
                22,
                17,
              ),
              suffixIcon: suffix,
              prefixIcon: inlineLabel
                  ? _InlineLabel(label: label, color: tone.foreground)
                  : null,
              prefixIconConstraints: const BoxConstraints(),
              border: idle,
              enabledBorder: idle,
              disabledBorder: idle,
              focusedBorder: focused,
            ),
          ),
        ),
        if (error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: AppText.label.copyWith(color: errorColor),
              ),
            ),
          ),
      ],
    );
  }
}

class _InlineLabel extends StatelessWidget {
  const _InlineLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 22, right: 10),
    child: SizedBox(
      width: MediaQuery.textScalerOf(context).scale(74),
      child: ExcludeSemantics(
        child: Text(label, style: AppText.label.copyWith(color: color)),
      ),
    ),
  );
}

/// Begrenzt auf UTF-16-Einheiten wie die Firestore-Regeln. Der Formatter von
/// Flutter zählt sichtbare Zeichen: Ein Text mit vielen Emojis wäre dann für
/// den Server zu lang und ginge nach dem Speichern verloren.
class _LengthLimit extends TextInputFormatter {
  const _LengthLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.length <= max) return newValue;
    if (oldValue.text.length == max && oldValue.selection.isCollapsed) {
      return oldValue;
    }
    var end = 0;
    for (final character in newValue.text.characters) {
      if (end + character.length > max) break;
      end += character.length;
    }
    return TextEditingValue(
      text: newValue.text.substring(0, end),
      selection: TextSelection(
        baseOffset: newValue.selection.start.clamp(0, end),
        extentOffset: newValue.selection.end.clamp(0, end),
      ),
    );
  }
}
