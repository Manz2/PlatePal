import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/pill_field.dart';

/// Feld, das seinen Text selbst hält und Änderungen an den Entwurf meldet.
class DraftField extends StatefulWidget {
  const DraftField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.hint,
    this.error,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.maxLength,
    this.maxLines = 1,
    this.inputFormatters = const [],
    super.key,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? hint;
  final String? error;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final int? maxLength;
  final int maxLines;
  final List<TextInputFormatter> inputFormatters;

  @override
  State<DraftField> createState() => _DraftFieldState();
}

class _DraftFieldState extends State<DraftField> {
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PillField(
    label: widget.label,
    controller: _controller,
    onChanged: widget.onChanged,
    hint: widget.hint,
    error: widget.error,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    textCapitalization: widget.textCapitalization,
    autocorrect: widget.autocorrect,
    maxLength: widget.maxLength,
    maxLines: widget.maxLines,
    inputFormatters: widget.inputFormatters,
  );
}
