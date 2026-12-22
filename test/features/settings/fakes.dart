import 'package:platepal/core/firebase/firestore_session.dart';

/// [pending] steuert die Bestätigung des Servers.
class FakeFirestoreSession implements FirestoreSession {
  FakeFirestoreSession([List<String>? log]) : log = log ?? [];

  final List<String> log;

  /// Ohne Wert bestätigt er sofort. Kein fertiges Future als Vorgabe: Es
  /// gehörte zur Zone von `setUp` und würde im Widget-Test nie fertig.
  Future<void>? pending;
  void Function()? onClear;

  @override
  Future<void> waitForPendingWrites() => pending ?? Future.value();

  @override
  Future<void> clearLocalCache() async {
    onClear?.call();
    log.add('clear');
  }
}
