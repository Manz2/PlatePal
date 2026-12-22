import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Begrenzt Eingaben auf [max] UTF-16-Einheiten.
///
/// `LengthLimitingTextInputFormatter` zählt sichtbare Zeichen. Ein Emoji kann
/// aus vielen Einheiten bestehen, und die Firestore-Regeln würden den Text dann
/// als zu lang ablehnen.
class TextLengthFormatter extends TextInputFormatter {
  TextLengthFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final length = newValue.text.length;
    // Kürzen geht immer, auch bei einem zu langen alten Text.
    if (length <= max || length < oldValue.text.length) return newValue;
    if (oldValue.text.length >= max) return oldValue;
    final buffer = StringBuffer();
    for (final character in newValue.text.characters) {
      if (buffer.length + character.length > max) break;
      buffer.write(character);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: newValue.selection.copyWith(
        baseOffset: math.min(newValue.selection.start, text.length),
        extentOffset: math.min(newValue.selection.end, text.length),
      ),
    );
  }
}
