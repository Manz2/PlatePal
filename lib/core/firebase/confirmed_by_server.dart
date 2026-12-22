import 'dart:async';

import '../error/failure.dart';

/// Wartezeit auf den Server, wenn der Cache nichts kennt.
const serverTimeout = Duration(seconds: 8);

/// Eine leere Antwort zählt am Anfang erst, wenn der Server sie bestätigt: Auf
/// einem neuen Gerät ohne Netz ist nur der Cache leer. Kommt innerhalb von
/// [timeout] nichts Brauchbares, meldet der Stream einmal [Failure.network] und
/// läuft weiter. Nach dem ersten Wert geht alles durch, auch das Löschen des
/// letzten Eintrags ohne Netz.
Stream<T> confirmedByServer<T>(
  Stream<({T value, bool isEmpty, bool isFromCache})> snapshots, {
  Duration timeout = serverTimeout,
}) {
  late final StreamSubscription<void> subscription;
  late final Timer timer;
  late final StreamController<T> controller;
  var started = false;
  controller = StreamController(
    onListen: () {
      timer = Timer(
        timeout,
        () => controller.addError(const Failure.network(), StackTrace.current),
      );
      subscription = snapshots.listen(
        (snapshot) {
          if (!started && snapshot.isEmpty && snapshot.isFromCache) return;
          started = true;
          timer.cancel();
          controller.add(snapshot.value);
        },
        onError: (Object error, StackTrace stack) {
          timer.cancel();
          controller.addError(error, stack);
        },
        onDone: () {
          timer.cancel();
          unawaited(controller.close());
        },
      );
    },
    onCancel: () {
      timer.cancel();
      return subscription.cancel();
    },
  );
  return controller.stream;
}
