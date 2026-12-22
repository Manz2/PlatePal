import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/device/alarm_signal.dart';
import '../../../core/time/clock_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../domain/cooking_timer.dart';

part 'cooking_timer_notifier.g.dart';

/// Der eine Timer der App; `null`, wenn keiner gestellt ist.
///
/// Er läuft weiter, wenn der Kochmodus zugeht. Maßgeblich ist der
/// Endzeitpunkt: Nach einer Pause im Hintergrund stimmt die Zeit sofort wieder.
@Riverpod(keepAlive: true)
class CookingTimerNotifier extends _$CookingTimerNotifier {
  static const _second = Duration(seconds: 1);

  /// Danach ist „Zeit ist um“ beim nächsten Kochen keine Nachricht mehr.
  static const _staleAfter = Duration(minutes: 30);

  Timer? _wakeUp;

  @override
  CookingTimer? build() {
    ref
      ..watch(currentUidProvider)
      ..onDispose(() => _wakeUp?.cancel());
    return null;
  }

  void start(Duration duration) {
    ref.read(alarmSignalProvider).stop();
    _update(ref.read(clockProvider).now().add(duration));
  }

  /// Bricht den Timer ab oder bestätigt, dass die Zeit um ist.
  void stop() {
    _wakeUp?.cancel();
    ref.read(alarmSignalProvider).stop();
    state = null;
  }

  /// Räumt einen Timer weg, der schon lange abgelaufen ist.
  void clearStale() {
    final timer = state;
    if (timer == null || !timer.isOver) return;
    final now = ref.read(clockProvider).now();
    if (now.difference(timer.endsAt) > _staleAfter) stop();
  }

  void _update(DateTime endsAt) {
    _wakeUp?.cancel();
    final left = endsAt.difference(ref.read(clockProvider).now());
    if (left <= Duration.zero) {
      state = CookingTimer(endsAt: endsAt, remaining: Duration.zero);
      ref.read(alarmSignalProvider).start();
      return;
    }
    final seconds = (left.inMicroseconds / _second.inMicroseconds).ceil();
    state = CookingTimer(endsAt: endsAt, remaining: _second * seconds);
    // Bis zum nächsten Wechsel der Anzeige.
    _wakeUp = Timer(left - _second * (seconds - 1), () => _update(endsAt));
  }
}
