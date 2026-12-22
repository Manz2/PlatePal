@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/l10n/app_localizations_de.dart';

import '../../../helpers/app_harness.dart';

void main() {
  final l10n = AppLocalizationsDe();

  Future<AppHarness> verify(
    WidgetTester tester, {
    bool registered = true,
    Brightness brightness = Brightness.light,
  }) => AppHarness.pump(
    tester,
    location: Routes.verifyEmail,
    brightness: brightness,
    configure: (app) {
      app.auth.user.value = const AuthUser(uid: 'uid', emailVerified: false);
      if (registered) {
        app.prefs.values[DeviceSettingsKeys.authRegisteredUids] = ['uid'];
      }
    },
  );

  Future<void> send(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  for (final brightness in Brightness.values) {
    final suffix = brightness == Brightness.light ? '' : '_dunkel';

    testWidgets('Anmelden ${brightness.name}', (tester) async {
      final app = await AppHarness.pump(
        tester,
        location: Routes.login,
        brightness: brightness,
      );
      await app.screenshot('anmelden$suffix');
    });

    testWidgets('Postfach ${brightness.name}', (tester) async {
      final app = await verify(tester, brightness: brightness);
      await app.screenshot('postfach$suffix');
    });
  }

  testWidgets('Anmelden Englisch', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.login,
      locale: const Locale('en'),
    );
    await app.screenshot('anmelden_en');
  });

  testWidgets('Anmelden mit Fehler', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.login,
      configure: (app) =>
          app.auth.error = const Failure.auth('invalid-credential'),
    );
    await tester.enterText(find.byType(EditableText).at(0), 'erik@beispiel.de');
    await tester.enterText(find.byType(EditableText).at(1), 'geheim');
    await send(tester);
    await app.screenshot('anmelden_fehler');
  });

  testWidgets('Konto anlegen', (tester) async {
    final app = await AppHarness.pump(tester, location: Routes.register);
    await app.screenshot('konto_anlegen');
  });

  testWidgets('Nachfrage für Bestandskonten', (tester) async {
    final app = await verify(tester, registered: false);
    await app.screenshot('postfach_nachfrage');
  });

  testWidgets('Passwort vergessen und Link unterwegs', (tester) async {
    final app = await AppHarness.pump(tester, location: Routes.passwordReset);
    await app.screenshot('passwort');

    await tester.enterText(find.byType(EditableText), 'erik@beispiel.de');
    await send(tester);
    expect(find.text(l10n.authResetSent), findsOneWidget);
    await app.screenshot('passwort_post');
  });

  testWidgets('Name', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.name,
      configure: (app) => app.profile.profile.value = null,
    );
    await tester.enterText(find.byType(EditableText), 'Erik');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await app.screenshot('name');
  });
}
