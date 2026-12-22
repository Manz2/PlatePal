import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/pill_field.dart';
import '../../../shared/widgets/plate.dart';
import '../application/auth_actions.dart';
import 'auth_widgets.dart';

/// Anmelden. Weiter geht es über den Router, sobald die Sitzung steht.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const image = 'assets/images/pizza.jpg';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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
          .read(authFormActionsProvider(AuthFormKind.login).notifier)
          .submit(email: email, password: _password.text),
    );
  }

  void _open(String route) {
    FocusScope.of(context).unfocus();
    unawaited(context.push(route));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = ref.watch(authFormActionsProvider(AuthFormKind.login));
    final busy = action.isLoading || ref.watch(authSessionSubmissionProvider);

    return ColorPage(
      tone: AppPalette.tomato,
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(child: _Hero()),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    // Passwort-Manager speichern nur, wenn die Seite während
                    // oder nach der Anmeldung verschwindet.
                    child: AutofillGroup(
                      onDisposeAction: busy || (action.value ?? false)
                          ? AutofillContextAction.commit
                          : AutofillContextAction.cancel,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          AuthTitle(l10n.appTitle, size: 64),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              l10n.authTagline,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          if (action.error case final error? when !busy)
                            AuthErrorNotice(error),
                          PillField(
                            label: l10n.authEmail,
                            controller: _email,
                            error: _emailError,
                            onChanged: (_) {
                              if (_emailError != null) {
                                setState(() => _emailError = null);
                              }
                            },
                            onSubmitted: (_) => _passwordFocus.requestFocus(),
                            enabled: !busy,
                            inlineLabel: true,
                            onColor: true,
                            autocorrect: false,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.username,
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
                            inlineLabel: true,
                            autofillHints: const [AutofillHints.password],
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: LinkButton(
                              label: l10n.authForgotPassword,
                              onPressed: busy
                                  ? null
                                  : () => _open(Routes.passwordReset),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: PillButton(
                              label: l10n.authLogin,
                              busy: busy,
                              onPressed: _submit,
                            ),
                          ),
                          LinkButton(
                            label: l10n.authRegisterPrompt,
                            onPressed: busy
                                ? null
                                : () => _open(Routes.register),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Großer Teller, der oben aus dem Bild ragt und so viel zeigt, wie über dem
/// Formular Platz ist.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = max(520.0, width * 4 / 3);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 96),
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (width - size) / 2,
              bottom: 40,
              child: Plate(
                size: size,
                child: Image.asset(
                  LoginScreen.image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
