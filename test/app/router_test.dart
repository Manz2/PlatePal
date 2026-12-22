import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/router.dart';
import 'package:platepal/core/config/update_required.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/auth/application/email_verification.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

void main() {
  group('gateRedirect', () {
    test('abgemeldet bleiben nur die Anmeldeseiten offen', () {
      expect(gateRedirect(AppGate.signedOut, Routes.today), Routes.login);
      expect(gateRedirect(AppGate.signedOut, Routes.login), isNull);
      expect(gateRedirect(AppGate.signedOut, Routes.register), isNull);
      expect(gateRedirect(AppGate.signedOut, Routes.passwordReset), isNull);
    });

    test('ohne Bestätigung oder Namen geht es nicht weiter', () {
      expect(
        gateRedirect(AppGate.verifyEmail, Routes.today),
        Routes.verifyEmail,
      );
      expect(gateRedirect(AppGate.name, Routes.recipes), Routes.name);
      expect(gateRedirect(AppGate.name, Routes.name), isNull);
    });

    test('eine zu alte Version kommt nirgends mehr hin', () {
      const gate = AppGate.updateRequired;
      for (final location in [Routes.login, Routes.today, Routes.splash]) {
        expect(gateRedirect(gate, location), Routes.updateRequired);
      }
      expect(gateRedirect(gate, Routes.updateRequired), isNull);
      expect(gateRedirect(AppGate.app, Routes.updateRequired), Routes.today);
    });

    test('angemeldet führen Anmeldeseiten zum Start, andere bleiben', () {
      expect(gateRedirect(AppGate.app, Routes.login), Routes.today);
      expect(gateRedirect(AppGate.app, Routes.splash), Routes.today);
      expect(gateRedirect(AppGate.app, Routes.recipe('a')), isNull);
    });
  });

  group('appGate', () {
    const erik = UserProfile(displayName: 'Erik');

    Future<AppGate> gate({
      bool? updateRequired = false,
      Stream<UserProfile?> profile = const Stream.empty(),
    }) async {
      final container = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          updateRequiredProvider.overrideWith(
            (_) => updateRequired ?? Completer<bool>().future,
          ),
          authDestinationProvider.overrideWithValue(AuthDestination.home),
          userProfileProvider.overrideWith((_) => profile),
        ],
      )..listen(appGateProvider, (_, _) {});
      await pumpEventQueue();
      return container.read(appGateProvider);
    }

    test('Profil entscheidet über Name oder App', () async {
      final waiting = StreamController<UserProfile?>();
      addTearDown(waiting.close);
      expect(await gate(profile: waiting.stream), AppGate.splash);
      expect(await gate(profile: Stream.value(null)), AppGate.name);
      expect(await gate(profile: Stream.value(erik)), AppGate.app);
      expect(
        await gate(profile: Stream.error(const Failure.network())),
        AppGate.app,
        reason: 'ohne Netz darf niemand ausgesperrt sein',
      );
    });

    test('Mindestversion geht vor, wartet aber auf Gewissheit', () async {
      final profile = Stream.value(erik);
      expect(
        await gate(updateRequired: true, profile: profile),
        AppGate.updateRequired,
      );
      expect(
        await gate(updateRequired: null, profile: Stream.value(erik)),
        AppGate.app,
      );
    });
  });
}
