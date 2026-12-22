import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/auth/presentation/auth_error_message.dart';
import 'package:platepal/l10n/app_localizations_de.dart';
import 'package:platepal/shared/widgets/buttons.dart';
import 'package:platepal/shared/widgets/notice.dart';
import 'package:platepal/shared/widgets/plate.dart';

import '../../../helpers/app_harness.dart';

final l10n = AppLocalizationsDe();

const unverified = AuthUser(uid: 'uid', emailVerified: false);

Finder field(int index) => find.byType(EditableText).at(index);

PillButton button(WidgetTester tester, String label) =>
    tester.widget(find.widgetWithText(PillButton, label));

Future<void> tap(WidgetTester tester, String label) async {
  final finder = find.text(label).last;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  const email = 'test@example.invalid';

  group('Anmelden', () {
    testWidgets('zeigt Teller und Feldfehler bei leeren Eingaben', (
      tester,
    ) async {
      final app = await AppHarness.pump(tester, location: Routes.login);
      expect(find.byType(Plate), findsOneWidget);

      await tap(tester, l10n.authLogin);
      expect(find.text(l10n.authEmailRequired), findsOneWidget);
      expect(find.text(l10n.authPasswordRequired), findsOneWidget);
      expect(app.auth.calls, isEmpty);

      await tester.enterText(field(0), email);
      await tester.pump();
      expect(find.text(l10n.authEmailRequired), findsNothing);
    });

    testWidgets('ist beschäftigt und behält die Eingaben beim Fehler', (
      tester,
    ) async {
      final pending = Completer<void>();
      final app = await AppHarness.pump(
        tester,
        location: Routes.login,
        configure: (app) => app.auth.pending = pending.future,
      );
      await tester.enterText(field(0), ' $email ');
      await tester.enterText(field(1), 'geheim');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(app.auth.calls, ['signIn $email']);
      expect(button(tester, l10n.authLogin).busy, isTrue);

      pending.completeError(const Failure.auth('invalid-credential'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.authErrorTitle), findsOneWidget);
      expect(find.text(l10n.authErrorCredentials), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(Notice)).dy,
        lessThan(tester.getTopLeft(field(0)).dy),
      );
      expect(find.text(' $email '), findsOneWidget);
      expect(find.text('geheim'), findsOneWidget);
      expect(button(tester, l10n.authLogin).busy, isFalse);
    });

    testWidgets('Tastatur geht zum Passwort, das sich anzeigen lässt', (
      tester,
    ) async {
      await AppHarness.pump(tester, location: Routes.login);
      await tester.showKeyboard(field(0));
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();

      EditableText password() => tester.widget(field(1));
      expect(password().focusNode.hasFocus, isTrue);
      expect(password().obscureText, isTrue);
      expect(password().autofillHints, [AutofillHints.password]);
      await tester.tap(find.bySemanticsLabel(l10n.authShowPassword));
      await tester.pump();
      expect(password().obscureText, isFalse);
      await tester.tap(find.bySemanticsLabel(l10n.authHidePassword));
      await tester.pump();
      expect(password().obscureText, isTrue);
    });

    testWidgets('öffnet Registrierung und Zurücksetzen und kommt zurück', (
      tester,
    ) async {
      await AppHarness.pump(tester, location: Routes.login);

      await tap(tester, l10n.authRegisterPrompt);
      expect(find.text(l10n.authRegisterIntro), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l10n.authToLogin));
      await tester.pumpAndSettle();
      expect(find.text(l10n.authTagline), findsOneWidget);

      await tap(tester, l10n.authForgotPassword);
      expect(find.text(l10n.authResetIntro), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l10n.authToLogin));
      await tester.pumpAndSettle();
      expect(find.text(l10n.authTagline), findsOneWidget);
    });
  });

  testWidgets('Konto anlegen zeigt den Fehler und behält die Eingaben', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.register,
      configure: (app) => app.auth.error = const Failure.auth('weak-password'),
    );
    await tap(tester, l10n.authRegisterTitle);
    expect(find.text(l10n.authPasswordRequired), findsOneWidget);
    expect(app.auth.calls, isEmpty);

    await tester.enterText(field(0), email);
    await tester.enterText(field(1), '123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(app.auth.calls, ['register $email']);
    expect(find.text(l10n.authErrorWeakPassword), findsOneWidget);
    expect(find.text(email), findsOneWidget);
  });

  testWidgets('Passwort vergessen: Fehler, Link unterwegs, noch mal', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.passwordReset,
      configure: (app) => app.auth.error = const Failure.network(),
    );
    await tap(tester, l10n.authResetSend);
    expect(find.text(l10n.authEmailRequired), findsOneWidget);

    await tester.enterText(field(0), email);
    await tap(tester, l10n.authResetSend);
    expect(find.text(l10n.errorNetwork), findsOneWidget);
    expect(find.text(email), findsOneWidget);

    app.auth.error = null;
    await tap(tester, l10n.authResetSend);
    expect(find.text(l10n.authResetSent), findsOneWidget);
    expect(find.text(l10n.authVerifySent), findsNothing);

    await tap(tester, l10n.authResend);
    expect(find.text(l10n.authVerifySent), findsOneWidget);
    expect(
      app.auth.calls.where((call) => call == 'resetPassword $email'),
      hasLength(3),
    );

    app.auth.error = const Failure.auth('too-many-requests');
    await tap(tester, l10n.authResend);
    expect(find.text(l10n.authErrorTooManyRequests), findsOneWidget);
    expect(find.text(l10n.authResetSent), findsOneWidget);

    await tap(tester, l10n.authToLogin);
    expect(app.location, Routes.login);
  });

  group('E-Mail bestätigen', () {
    Future<AppHarness> pump(WidgetTester tester, {required bool registered}) =>
        AppHarness.pump(
          tester,
          location: Routes.verifyEmail,
          configure: (app) {
            app.auth.user.value = unverified;
            if (registered) {
              app.prefs.values[DeviceSettingsKeys.authRegisteredUids] = ['uid'];
            }
          },
        );

    testWidgets('nach der Registrierung ohne „Später“', (tester) async {
      final app = await pump(tester, registered: true);
      expect(find.text(l10n.authVerifyLater), findsNothing);
      expect(find.text(l10n.authVerifyRequired), findsOneWidget);

      await tap(tester, l10n.authVerifyDone);
      expect(find.text(l10n.authStillUnverified), findsOneWidget);
      await tap(tester, l10n.authVerifyResend);
      expect(find.text(l10n.authVerifySent), findsOneWidget);
      app.auth.error = const Failure.network();
      await tap(tester, l10n.authVerifyDone);
      expect(find.text(l10n.errorNetwork), findsOneWidget);

      app.auth.error = null;
      await tap(tester, l10n.profileSignOut);
      expect(app.auth.user.value, isNull);
    });

    testWidgets('Bestandskonto: erst schicken, „Später“ wird vermerkt', (
      tester,
    ) async {
      final app = await pump(tester, registered: false);
      expect(find.text(l10n.authVerifyOptional), findsOneWidget);
      expect(find.text(l10n.authVerifyDone), findsNothing);
      // Das Anzeigen allein vermerkt nichts, sonst ginge es sofort weiter.
      expect(app.prefs.values, isEmpty);

      await tap(tester, l10n.authVerifySend);
      expect(app.auth.calls, contains('sendVerificationEmail'));
      expect(find.text(l10n.authVerifyDone), findsOneWidget);

      await tap(tester, l10n.authVerifyLater);
      expect(app.prefs.values[DeviceSettingsKeys.authPromptedUids], ['uid']);
    });
  });

  group('Name', () {
    Future<AppHarness> pump(WidgetTester tester) => AppHarness.pump(
      tester,
      location: Routes.name,
      configure: (app) => app.profile.profile.value = null,
    );

    testWidgets('zeigt den Anfangsbuchstaben und speichert getrimmt', (
      tester,
    ) async {
      final app = await pump(tester);
      await tap(tester, l10n.nameContinue);
      expect(find.text(l10n.nameRequired), findsOneWidget);

      await tester.enterText(field(0), '  erik ');
      await tester.pump();
      expect(find.text('E'), findsOneWidget);

      await tap(tester, l10n.nameContinue);
      expect(app.profile.profile.value?.displayName, 'erik');
    });

    testWidgets('nimmt höchstens 60 Zeichen', (tester) async {
      final app = await pump(tester);
      await tester.enterText(field(0), 'a' * 70);
      await tap(tester, l10n.nameContinue);
      expect(app.profile.profile.value?.displayName, 'a' * 60);
    });

    testWidgets('zeigt einen Fehler beim Speichern', (tester) async {
      final app = await pump(tester);
      app.profile.writeError = const Failure.permission();
      await tester.enterText(field(0), 'Erik');
      await tap(tester, l10n.nameContinue);
      expect(find.text(l10n.errorPermission), findsOneWidget);
      expect(find.text('Erik'), findsOneWidget);
    });
  });

  test('Fehlercodes werden zu Texten', () {
    final messages = {
      'invalid-credential': l10n.authErrorCredentials,
      'invalid-login-credentials': l10n.authErrorCredentials,
      'wrong-password': l10n.authErrorCredentials,
      'user-not-found': l10n.authErrorCredentials,
      'invalid-email': l10n.authErrorInvalidEmail,
      'email-already-in-use': l10n.authErrorEmailInUse,
      'weak-password': l10n.authErrorWeakPassword,
      'too-many-requests': l10n.authErrorTooManyRequests,
      'user-disabled': l10n.authErrorUserDisabled,
      'requires-recent-login': l10n.authErrorSession,
      'unknown-code': l10n.authErrorGeneric,
    };
    for (final MapEntry(:key, :value) in messages.entries) {
      expect(authErrorMessage(l10n, Failure.auth(key)), value, reason: key);
    }
    expect(authErrorMessage(l10n, const Failure.network()), l10n.errorNetwork);
    expect(authErrorMessage(l10n, StateError('x')), l10n.errorUnexpected);
  });
}
