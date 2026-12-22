import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/firebase/confirmed_by_server.dart';

typedef _Snapshot = ({String? value, bool isEmpty, bool isFromCache});

void main() {
  group('confirmedByServer', () {
    late StreamController<_Snapshot> snapshots;
    late List<Object?> events;

    // Läuft in Testzeit, deshalb als Widget-Test.
    void check(String name, Future<void> Function(WidgetTester tester) body) =>
        testWidgets(name, (tester) async {
          snapshots = StreamController();
          events = [];
          final subscription = confirmedByServer(
            snapshots.stream,
            timeout: const Duration(seconds: 8),
          ).listen(events.add, onError: (Object error) => events.add(error));
          await body(tester);
          unawaited(subscription.cancel());
          unawaited(snapshots.close());
        });

    check('leerer Cache ist kein Beweis, die Antwort des Servers schon', (
      tester,
    ) async {
      snapshots.add((value: null, isEmpty: true, isFromCache: true));
      await tester.pump(const Duration(seconds: 7));
      expect(events, isEmpty);
      snapshots.add((value: null, isEmpty: true, isFromCache: false));
      await tester.pump(const Duration(seconds: 10));
      expect(events, [null]);
    });

    check('ein Wert aus dem Cache gilt sofort', (tester) async {
      snapshots.add((value: 'Suppe', isEmpty: false, isFromCache: true));
      await tester.pump(const Duration(seconds: 10));
      expect(events, ['Suppe']);
    });

    check('ohne Antwort meldet es einmal fehlendes Netz und läuft weiter', (
      tester,
    ) async {
      await tester.pump(const Duration(seconds: 8));
      expect(events, [const Failure.network()]);
      snapshots.add((value: null, isEmpty: true, isFromCache: true));
      await tester.pump(const Duration(seconds: 20));
      expect(events, hasLength(1));
      snapshots.add((value: 'Suppe', isEmpty: false, isFromCache: false));
      await tester.pump();
      expect(events.last, 'Suppe');
    });

    check('nach dem ersten Wert gilt auch ein leerer Cache', (tester) async {
      snapshots
        ..add((value: 'Suppe', isEmpty: false, isFromCache: true))
        ..add((value: null, isEmpty: true, isFromCache: true));
      await tester.pump(const Duration(seconds: 10));
      expect(events, ['Suppe', null]);
    });

    check('Fehler beenden das Warten', (tester) async {
      snapshots.addError(const Failure.permission());
      await tester.pump(const Duration(seconds: 10));
      expect(events, [const Failure.permission()]);
    });
  });
}
