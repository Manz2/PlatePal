import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/notice.dart';
import '../../../shared/widgets/pill_field.dart';
import 'auth_error_message.dart';

/// Seitentitel; wächst mit der Schriftgröße nur begrenzt, damit keine Wörter
/// umbrechen.
class AuthTitle extends StatelessWidget {
  const AuthTitle(this.text, {required this.size, super.key});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AppText.title(size),
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
    ),
  );
}

/// Fehler einer Anfrage, direkt über den Feldern oder Knöpfen.
class AuthErrorNotice extends StatelessWidget {
  const AuthErrorNotice(this.error, {this.tone, super.key});

  final Object error;
  final Tone? tone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Notice(
      title: l10n.authErrorTitle,
      message: authErrorMessage(l10n, error),
      tone: tone,
    );
  }
}

/// Passwortfeld mit Knopf zum Anzeigen und Verbergen.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.autofillHints,
    required this.onSubmitted,
    this.focusNode,
    this.error,
    this.onChanged,
    this.enabled = true,
    this.inlineLabel = false,
    super.key,
  });

  final TextEditingController controller;
  final Iterable<String> autofillHints;
  final VoidCallback onSubmitted;
  final FocusNode? focusNode;
  final String? error;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool inlineLabel;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  var _visible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PillField(
      label: l10n.authPassword,
      controller: widget.controller,
      focusNode: widget.focusNode,
      error: widget.error,
      onChanged: widget.onChanged,
      onSubmitted: (_) => widget.onSubmitted(),
      enabled: widget.enabled,
      inlineLabel: widget.inlineLabel,
      onColor: true,
      obscureText: !_visible,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      autofillHints: widget.autofillHints,
      suffix: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: RoundIconButton(
          icon: AppIcons.eye,
          label: _visible ? l10n.authHidePassword : l10n.authShowPassword,
          background: Colors.transparent,
          color: AppPalette.ink,
          onPressed: () => setState(() => _visible = !_visible),
        ),
      ),
    );
  }
}
