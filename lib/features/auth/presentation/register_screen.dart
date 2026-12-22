import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/pill_field.dart';
import '../application/auth_actions.dart';
import 'auth_form_page.dart';
import 'auth_widgets.dart';

/// Konto anlegen; danach führt der Router zur Bestätigung.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    setState(() {
      _emailError = email.isEmpty ? l10n.authEmailRequired : null;
      _passwordError = _password.text.isEmpty
          ? l10n.authPasswordRequired
          : null;
    });
    if (_emailError != null || _passwordError != null) return;
    FocusScope.of(context).unfocus();
    unawaited(
      ref
          .read(authFormActionsProvider(AuthFormKind.registration).notifier)
          .submit(email: email, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = ref.watch(
      authFormActionsProvider(AuthFormKind.registration),
    );
    final busy = action.isLoading || ref.watch(authSessionSubmissionProvider);

    return AutofillGroup(
      onDisposeAction: busy || (action.value ?? false)
          ? AutofillContextAction.commit
          : AutofillContextAction.cancel,
      child: AuthFormPage(
        children: [
          AuthTitle(l10n.authRegisterTitle, size: 44),
          Text(
            l10n.authRegisterIntro,
            style: const TextStyle(fontSize: 19, height: 1.35),
          ),
          if (action.error case final error? when !busy) AuthErrorNotice(error),
          PillField(
            label: l10n.authEmail,
            controller: _email,
            error: _emailError,
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            onSubmitted: (_) => _passwordFocus.requestFocus(),
            enabled: !busy,
            onColor: true,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [
              AutofillHints.newUsername,
              AutofillHints.email,
            ],
          ),
          PasswordField(
            controller: _password,
            focusNode: _passwordFocus,
            error: _passwordError,
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
              }
            },
            onSubmitted: _submit,
            enabled: !busy,
            autofillHints: const [AutofillHints.newPassword],
          ),
          Text(l10n.authPasswordHint, style: const TextStyle(fontSize: 16)),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: PillButton(
              label: l10n.authRegister,
              style: PillStyle.mustard,
              busy: busy,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}
