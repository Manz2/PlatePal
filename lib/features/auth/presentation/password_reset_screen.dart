import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/notice.dart';
import '../../../shared/widgets/pill_field.dart';
import '../application/auth_actions.dart';
import 'auth_form_page.dart';
import 'auth_widgets.dart';
import 'inbox_page.dart';

/// Passwort vergessen: erst das Formular, nach dem Senden „Link unterwegs“.
class PasswordResetScreen extends ConsumerStatefulWidget {
  const PasswordResetScreen({super.key});

  @override
  ConsumerState<PasswordResetScreen> createState() =>
      _PasswordResetScreenState();
}

class _PasswordResetScreenState extends ConsumerState<PasswordResetScreen> {
  static final _provider = authFormActionsProvider(AuthFormKind.passwordReset);

  final _email = TextEditingController();
  String? _emailError;

  /// Adresse, an die schon ein Link ging.
  String? _sentTo;
  var _resent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    setState(() => _emailError = email.isEmpty ? l10n.authEmailRequired : null);
    if (email.isEmpty) return;
    FocusScope.of(context).unfocus();
    unawaited(_send(email));
  }

  Future<void> _send(String email) async {
    setState(() => _resent = false);
    // Der Zustand lebt, weil `build` ihn beobachtet.
    await ref.read(_provider.notifier).submit(email: email, password: '');
    if (!mounted || !(ref.read(_provider).value ?? false)) return;
    setState(() {
      _resent = _sentTo != null;
      _sentTo = email;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = ref.watch(_provider);
    final busy = action.isLoading;
    final error = busy ? null : action.error;

    if (_sentTo case final email?) {
      return InboxPage(
        tone: AppPalette.spinach,
        title: l10n.authInboxTitle,
        message: l10n.authResetSent,
        actions: [
          if (error != null)
            AuthErrorNotice(error)
          else if (_resent && !busy)
            Notice(message: l10n.authVerifySent),
          PillButton(
            label: l10n.authToLogin,
            style: PillStyle.mustard,
            onPressed: () => backToLogin(context),
          ),
          PillButton(
            label: l10n.authResend,
            style: PillStyle.outline,
            busy: busy,
            onPressed: () => unawaited(_send(email)),
          ),
        ],
      );
    }

    return AuthFormPage(
      spacing: 20,
      children: [
        AuthTitle(l10n.authResetTitle, size: 44),
        Text(
          l10n.authResetIntro,
          style: const TextStyle(fontSize: 19, height: 1.35),
        ),
        if (error != null) AuthErrorNotice(error),
        PillField(
          label: l10n.authEmail,
          controller: _email,
          error: _emailError,
          onChanged: (_) {
            if (_emailError != null) setState(() => _emailError = null);
          },
          onSubmitted: (_) => _submit(),
          enabled: !busy,
          onColor: true,
          autocorrect: false,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: PillButton(
            label: l10n.authResetSend,
            style: PillStyle.mustard,
            busy: busy,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}
