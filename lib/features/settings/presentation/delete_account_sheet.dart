import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/pill_field.dart';
import '../../auth/presentation/auth_error_message.dart';
import '../application/account_actions.dart';

/// Account löschen: Bestätigung mit Passwort, Fehler bleiben im Blatt.
Future<void> showDeleteAccountSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: AppLocalizations.of(context).deleteAccountTitle,
  builder: (_) => [const _DeleteAccountForm()],
);

class _DeleteAccountForm extends ConsumerStatefulWidget {
  const _DeleteAccountForm();

  @override
  ConsumerState<_DeleteAccountForm> createState() => _DeleteAccountFormState();
}

class _DeleteAccountFormState extends ConsumerState<_DeleteAccountForm> {
  final _password = TextEditingController();
  var _hidden = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (ref.read(accountActionsProvider)) return;
    final l10n = AppLocalizations.of(context);
    if (_password.text.isEmpty) {
      setState(() => _error = l10n.authPasswordRequired);
      return;
    }
    setState(() => _error = null);
    final failure = await ref
        .read(accountActionsProvider.notifier)
        .deleteAccount(_password.text);
    // Bei Erfolg leitet der Router weiter und nimmt das Blatt mit.
    if (failure == null || !mounted) return;
    setState(() => _error = _message(l10n, failure));
  }

  /// Hier gibt es kein E-Mail-Feld, deshalb ein eigener Text zum Passwort.
  String _message(AppLocalizations l10n, Failure failure) => switch (failure) {
    AuthFailure(code: 'wrong-password' || 'invalid-credential') =>
      l10n.authErrorPassword,
    _ => authErrorMessage(l10n, failure),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(accountActionsProvider);
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(l10n.deleteAccountMessage, style: AppText.body),
          PillField(
            label: l10n.deleteAccountPassword,
            controller: _password,
            obscureText: _hidden,
            autocorrect: false,
            enabled: !busy,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            error: _error,
            onSubmitted: (_) => unawaited(_delete()),
            suffix: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: IconButton(
                tooltip: _hidden
                    ? l10n.authShowPassword
                    : l10n.authHidePassword,
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: const AppIcon(AppIcons.eye),
              ),
            ),
          ),
          PillButton(
            label: l10n.profileDeleteAccount,
            style: PillStyle.danger,
            busy: busy,
            onPressed: () => unawaited(_delete()),
          ),
          PillButton(
            label: l10n.recipeKeep,
            style: PillStyle.outline,
            onPressed: busy ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
