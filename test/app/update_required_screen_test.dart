import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/app/update_required_screen.dart';
import 'package:platepal/core/error/app_logger.dart';

import '../helpers/app_harness.dart';
import '../helpers/recording_logger.dart';

void main() {
  testWidgets('erklärt das Update und bietet den Store an', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.updateRequired,
      overrides: [appLoggerProvider.overrideWithValue(RecordingLogger())],
    );
    expect(find.text('Zeit für ein Update'), findsOneWidget);

    final opened = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        opened.add((call.arguments as Map)['url']);
        // Ohne Store-App bleibt der Browser.
        if (opened.length == 1) throw PlatformException(code: 'kein Store');
        return true;
      },
    );
    await tester.tap(find.text('Zum Store'));
    await tester.pumpAndSettle();
    expect(opened, [
      'market://details?id=com.platepal.android',
      'https://play.google.com/store/apps/details?id=com.platepal.android',
    ]);
  });

  testWidgets('passt auf kleine Handys mit großer Schrift', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.updateRequired,
      width: 360,
      height: 640,
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Zum Store'));
    await tester.pumpAndSettle();
    expect(find.text('Zum Store').hitTestable(), findsOneWidget);
  });

  test('iOS führt zur Suche im App Store', () {
    final uri = storeUris(TargetPlatform.iOS).first;
    expect(uri.scheme, 'itms-apps');
    expect(uri.queryParameters['term'], 'PlatePal');
  });
}
