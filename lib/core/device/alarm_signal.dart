import 'dart:async';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'alarm_signal.g.dart';

/// Macht mit Vibration und Systemton auf sich aufmerksam.
class AlarmSignal {
  static const _pulses = 8;
  static const _pause = Duration(milliseconds: 700);

  Timer? _timer;

  void start() {
    stop();
    var left = _pulses;
    void pulse() {
      unawaited(HapticFeedback.vibrate());
      // `alert` spielt auf Handys nichts ab.
      unawaited(SystemSound.play(SystemSoundType.click));
      if (--left == 0) stop();
    }

    _timer = Timer.periodic(_pause, (_) => pulse());
    pulse();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}

@Riverpod(keepAlive: true)
AlarmSignal alarmSignal(Ref ref) {
  final signal = AlarmSignal();
  ref.onDispose(signal.stop);
  return signal;
}
