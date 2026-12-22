import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/device/alarm_signal.dart';
import 'package:platepal/core/time/clock_provider.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/cooking/application/cooking_timer_notifier.dart';

import '../recording_alarm.dart';

void main() {
  late DateTime now;
  late RecordingAlarm alarm;
  late ProviderContainer container;

  setUp(() {
    now = DateTime(2026, 1, 1, 18);
    alarm = RecordingAlarm();
    container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(Clock(() => now)),
        alarmSignalProvider.overrideWithValue(alarm),
        currentUidProvider.overrideWithValue('uid'),
      ],
    );
  });

  CookingTimerNotifier notifier() =>
      container.read(cookingTimerProvider.notifier);

  Future<void> advance(WidgetTester tester, Duration by) async {
    now = now.add(by);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('zählt herunter und meldet sich genau einmal', (tester) async {
    notifier().start(const Duration(seconds: 3));
    expect(container.read(cookingTimerProvider)!.remaining.inSeconds, 3);

    await advance(tester, const Duration(seconds: 1));
    expect(container.read(cookingTimerProvider)!.remaining.inSeconds, 2);
    await advance(tester, const Duration(seconds: 1));
    expect(alarm.starts, 0);
    await advance(tester, const Duration(seconds: 1));
    expect(container.read(cookingTimerProvider)!.isOver, isTrue);
    expect(alarm.starts, 1);

    await advance(tester, const Duration(seconds: 5));
    expect(alarm.starts, 1);
    container.dispose();
  });

  testWidgets('stimmt nach einer Pause im Hintergrund', (tester) async {
    notifier().start(const Duration(minutes: 10));
    await advance(tester, const Duration(minutes: 4));
    expect(container.read(cookingTimerProvider)!.remaining.inMinutes, 6);
    await advance(tester, const Duration(hours: 1));
    expect(container.read(cookingTimerProvider)!.isOver, isTrue);
    expect(alarm.starts, 1);
    container.dispose();
  });

  testWidgets('Stoppen beendet Timer und Signal', (tester) async {
    notifier().start(const Duration(seconds: 1));
    await advance(tester, const Duration(seconds: 1));
    notifier().stop();
    expect(container.read(cookingTimerProvider), isNull);
    expect(alarm.ringing, isFalse);
    container.dispose();
  });

  testWidgets('nur ein lange abgelaufener Timer wird weggeräumt', (
    tester,
  ) async {
    notifier().start(const Duration(minutes: 1));
    notifier().clearStale();
    expect(container.read(cookingTimerProvider), isNotNull);
    await advance(tester, const Duration(minutes: 5));
    notifier().clearStale();
    expect(container.read(cookingTimerProvider)!.isOver, isTrue);
    now = now.add(const Duration(hours: 2));
    notifier().clearStale();
    expect(container.read(cookingTimerProvider), isNull);
    container.dispose();
  });
}
