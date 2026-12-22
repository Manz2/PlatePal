import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/notice.dart';
import '../application/auth_actions.dart';
import '../application/auth_providers.dart';
import '../application/email_verification.dart';
import 'auth_widgets.dart';
import 'inbox_page.dart';

/// E-Mail bestätigen. Nach der Registrierung Pflicht, für Bestandskonten eine
/// Nachfrage mit „Später“.
class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    if (uid == null) return const SizedBox.shrink();
    return _VerifyEmail(key: ValueKey(uid), uid: uid);
  }
}

enum _Running { reload, send, signOut }

class _VerifyEmail extends ConsumerStatefulWidget {
  const _VerifyEmail({required this.uid, super.key});

  final String uid;

  @override
  ConsumerState<_VerifyEmail> createState() => _VerifyEmailState();
}

class _VerifyEmailState extends ConsumerState<_VerifyEmail> {
  _Running? _running;
  var _sent = false;

  VerificationActions get _actions =>
      ref.read(verificationActionsProvider(widget.uid).notifier);

  void _run(_Running running, Future<void> Function() action) {
    setState(() => _running = running);
    unawaited(action());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final uid = widget.uid;
    final required = ref.watch(
      verificationHistoryProvider.select(
        (history) => history.registered.contains(uid),
      ),
    );
    final initialFailure = ref.watch(
      registrationProvider.select(
        (registration) =>
            registration.uid == uid ? registration.emailFailure : null,
      ),
    );
    ref.listen(verificationActionsProvider(uid), (_, next) {
      if (next.value == VerificationFeedback.sent) {
        setState(() => _sent = true);
      }
    });
    final action = ref.watch(verificationActionsProvider(uid));
    final busy = action.isLoading;
    final mailSent = required || _sent;

    // Auf Senf braucht der Hinweis eine andere Fläche.
    final noticeTone = palette.isDark
        ? null
        : const Tone(AppPalette.white, AppPalette.ink);
    final feedback = switch (action) {
      _ when busy => null,
      AsyncError(:final error) => AuthErrorNotice(error, tone: noticeTone),
      AsyncData(value: VerificationFeedback.sent) => Notice(
        message: l10n.authVerifySent,
        tone: noticeTone,
      ),
      AsyncData(value: VerificationFeedback.stillUnverified) => Notice(
        message: l10n.authStillUnverified,
        tone: noticeTone,
      ),
      _ when initialFailure != null => AuthErrorNotice(
        initialFailure,
        tone: noticeTone,
      ),
      _ => null,
    };

    return InboxPage(
      tone: palette.mustardPage,
      title: mailSent ? l10n.authInboxTitle : l10n.authVerifyOptionalTitle,
      message: mailSent ? l10n.authVerifyRequired : l10n.authVerifyOptional,
      actions: [
        ?feedback,
        if (mailSent) ...[
          PillButton(
            label: l10n.authVerifyDone,
            busy: busy && _running == _Running.reload,
            onPressed: busy
                ? null
                : () => _run(_Running.reload, _actions.reload),
          ),
          PillButton(
            label: l10n.authVerifyResend,
            style: PillStyle.outline,
            busy: busy && _running == _Running.send,
            onPressed: busy ? null : () => _run(_Running.send, _actions.resend),
          ),
        ] else
          PillButton(
            label: l10n.authVerifySend,
            busy: busy && _running == _Running.send,
            onPressed: busy ? null : () => _run(_Running.send, _actions.resend),
          ),
        if (!required)
          PillButton(
            label: l10n.authVerifyLater,
            style: PillStyle.outline,
            onPressed: busy
                ? null
                // Vermerkt die Nachfrage; damit lässt der Router weiter.
                : () => unawaited(
                    ref
                        .read(verificationHistoryProvider.notifier)
                        .recordPrompt(uid),
                  ),
          ),
        Center(
          child: LinkButton(
            label: l10n.profileSignOut,
            onPressed: busy
                ? null
                : () => _run(_Running.signOut, _actions.signOut),
          ),
        ),
      ],
    );
  }
}
