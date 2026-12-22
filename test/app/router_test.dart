import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/router.dart';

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

    test('angemeldet führen Anmeldeseiten zum Start, andere bleiben', () {
      expect(gateRedirect(AppGate.app, Routes.login), Routes.today);
      expect(gateRedirect(AppGate.app, Routes.splash), Routes.today);
      expect(gateRedirect(AppGate.app, Routes.recipe('a')), isNull);
    });
  });
}
