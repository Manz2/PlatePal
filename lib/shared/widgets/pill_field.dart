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
        ExcludeSemantics(child: Text(label, style: AppText.label)),
        const SizedBox(height: 6),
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
              if (maxLength case final max?)
                LengthLimitingTextInputFormatter(max),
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 17,
              ),
              suffixIcon: suffix,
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
