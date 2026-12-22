import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/application/auth_actions.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/application/email_verification.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';

import '../../../helpers/fake_prefs.dart';
import '../../../helpers/fakes.dart';

void main() {
  const email = 'test@example.invalid';
  const password = 'a test password';
  const unverified = AuthUser(uid: 'uid', emailVerified: false);
  late FakeAuthRepository auth;
  late FakePrefs prefs;

  setUp(() {
    auth = FakeAuthRepository();
    prefs = FakePrefs();
  });

  ProviderContainer container() => ProviderContainer.test(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  Future<AuthDestination> destination(ProviderContainer container) async {
    container.listen(authDestinationProvider, (_, _) {});
    await pumpEventQueue();
    return container.read(authDestinationProvider);
  }

  test(
    'Registrierung wartet, bis eine laufende Anmeldung fertig ist',
    () async {
      final pending = Completer<void>();
      auth.pending = pending.future;
      final c = container();
      final login = authFormActionsProvider(AuthFormKind.login);
      final registration = authFormActionsProvider(AuthFormKind.registration);
      c
        ..listen(login, (_, _) {})
        ..listen(registration, (_, _) {});

      final running = c
          .read(login.notifier)
          .submit(email: email, password: password);
      await c
          .read(registration.notifier)
          .submit(email: email, password: password);
      expect(auth.calls, ['signIn $email']);

      pending.completeError(const Failure.auth('invalid-credential'));
      await running;
      expect(c.read(login).error, const Failure.auth('invalid-credential'));
      auth.pending = null;
      await c
          .read(registration.notifier)
          .submit(email: email, password: password);
      expect(auth.calls, contains('register $email'));
    },
  );

  test('nach der Registrierung ist die Bestätigung Pflicht', () async {
    final c = container();
    final registration = authFormActionsProvider(AuthFormKind.registration);
    c.listen(registration, (_, _) {});
    await c
        .read(registration.notifier)
        .submit(email: email, password: password);

    expect(auth.calls, contains('sendVerificationEmail'));
    expect(await destination(c), AuthDestination.verifyRequired);
    expect(prefs.values[DeviceSettingsKeys.authRegisteredUids], ['uid']);
  });

  test('Bestandskonten werden nur bis „Später“ gefragt', () async {
    auth.user.value = unverified;
    final c = container();
    expect(await destination(c), AuthDestination.verifyOptional);

    await c.read(verificationHistoryProvider.notifier).recordPrompt('uid');
    expect(await destination(c), AuthDestination.verifyPrompted);
  });

  test('Bestätigung prüfen meldet, wenn noch nichts passiert ist', () async {
    auth.user.value = unverified;
    final c = container();
    final actions = verificationActionsProvider('uid');
    c.listen(actions, (_, _) {});

    await c.read(actions.notifier).reload();
    expect(c.read(actions).value, VerificationFeedback.stillUnverified);
    await c.read(actions.notifier).resend();
    expect(c.read(actions).value, VerificationFeedback.sent);
    await c.read(actions.notifier).signOut();
    expect(auth.user.value, isNull);
  });
}
