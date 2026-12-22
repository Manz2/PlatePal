@Tags(['golden'])
library;

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/device/alarm_signal.dart';
import 'package:platepal/core/device/screen_wakelock.dart';
import 'package:platepal/core/time/clock_provider.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/sample_recipes.dart';
import '../recording_alarm.dart';

void main() {
  var now = DateTime(2026, 1, 1, 18);

  Future<AppHarness> pump(
    WidgetTester tester, {
    required int step,
    Brightness brightness = Brightness.light,
    double width = 390,
    double height = 844,
    double textScale = 1,
  }) async {
    final app = await AppHarness.pump(
      tester,
      location: Routes.cookRecipe('pizza', servings: 2),
      recipes: [samplePizza],
      brightness: brightness,
      width: width,
      height: height,
      textScale: textScale,
      overrides: [
        clockProvider.overrideWithValue(Clock(() => now)),
        alarmSignalProvider.overrideWithValue(RecordingAlarm()),
        setScreenWakelockProvider.overrideWithValue(
          ({required enabled}) async {},
        ),
      ],
    );
    for (var i = 1; i < step; i++) {
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
    }
    return app;
  }

  for (final brightness in Brightness.values) {
    testWidgets('Kochmodus ${brightness.name}', (tester) async {
      final app = await pump(tester, step: 4, brightness: brightness);
      await app.screenshot('cooking_${brightness.name}');
    });
  }

  testWidgets('Timer läuft und ist um', (tester) async {
    final app = await pump(tester, step: 4);
    await tester.tap(find.text('10 Minuten starten'));
    now = now.add(const Duration(seconds: 28));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await app.screenshot('cooking_timer_running');
    now = now.add(const Duration(minutes: 10));
    await tester.pump(const Duration(seconds: 1));
    await app.screenshot('cooking_timer_over');
  });

  testWidgets('Timer stellen', (tester) async {
    final app = await pump(tester, step: 1);
    await tester.tap(find.text('Timer stellen'));
    await tester.pumpAndSettle();
    await app.screenshot('cooking_timer_sheet');
  });

  testWidgets('alle Zutaten', (tester) async {
    final app = await pump(tester, step: 1);
    await tester.tap(find.text('Alle Zutaten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ricotta'));
    await tester.pumpAndSettle();
    await app.screenshot('cooking_all_ingredients');
  });

  testWidgets('kleines Handy, große Schrift', (tester) async {
    final app = await pump(
      tester,
      step: 5,
      width: 360,
      height: 640,
      textScale: 1.3,
    );
    await app.screenshot('cooking_small');
  });
}
