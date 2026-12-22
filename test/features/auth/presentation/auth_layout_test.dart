import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/l10n/app_localizations_de.dart';

import '../../../helpers/app_harness.dart';

/// Kleines Handy mit großer Schrift: kein Überlauf, alles erreichbar, auch
/// mit offener Tastatur.
void main() {
  final l10n = AppLocalizationsDe();

  final pages = <String, (String, String)>{
    'Anmelden': (Routes.login, l10n.authRegisterPrompt),
    'Konto anlegen': (Routes.register, l10n.authRegister),
    'Passwort vergessen': (Routes.passwordReset, l10n.authResetSend),
    'E-Mail bestätigen': (Routes.verifyEmail, l10n.profileSignOut),
    'Name': (Routes.name, l10n.nameContinue),
  };

  for (final MapEntry(key: name, value: (route, last)) in pages.entries) {
    testWidgets('$name bei 360 × 640 und Schrift 1,3', (tester) async {
      await AppHarness.pump(
        tester,
        location: route,
        width: 360,
        height: 640,
        textScale: 1.3,
        configure: (app) => app.auth.user.value = const AuthUser(
          uid: 'uid',
          emailVerified: false,
        ),
      );
      expect(tester.takeException(), isNull);

      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(last).last);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text(last).last).bottom,
        lessThanOrEqualTo(340),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Anmelden mit allen Fehlern und Link unterwegs', (tester) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.login,
      width: 360,
      height: 640,
      textScale: 1.3,
      configure: (app) =>
          app.auth.error = const Failure.auth('invalid-credential'),
    );
    await tester.enterText(
      find.byType(EditableText).at(0),
      'a@example.invalid',
    );
    await tester.enterText(find.byType(EditableText).at(1), 'geheim');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    app.auth.error = null;
    app.router.go(Routes.passwordReset);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'a@example.invalid');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text(l10n.authResetSent), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pflichtbestätigung bei 360 × 640', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.verifyEmail,
      width: 360,
      height: 640,
      textScale: 1.3,
      configure: (app) {
        app.auth.user.value = const AuthUser(uid: 'uid', emailVerified: false);
        app.prefs.values[DeviceSettingsKeys.authRegisteredUids] = ['uid'];
      },
    );
    expect(tester.takeException(), isNull);
  });
}
