import 'package:platepal/core/device/alarm_signal.dart';

/// Zählt Signale, statt zu vibrieren.
class RecordingAlarm implements AlarmSignal {
  var starts = 0;
  var ringing = false;

  @override
  void start() {
    starts++;
    ringing = true;
  }

  @override
  void stop() => ringing = false;
}
