import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/settings/data/firestore_user_profile_repository.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

typedef _Snapshot = ({UserProfile? profile, bool isFromCache});

void main() {
  const erik = UserProfile(displayName: 'Erik');

  group('Firestore', () {
    late FakeFirebaseFirestore firestore;
    late FirestoreUserProfileRepository repository;
    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FirestoreUserProfileRepository(firestore, 'a');
    });

    test('ohne Dokument gibt es kein Profil', () async {
      expect(await repository.watch().first, isNull);
    });

    test('Name und Bild lassen sich getrennt setzen', () async {
      await repository.setDisplayName('  Erik ');
      expect(await repository.watch().first, erik);
      await repository.setPhoto('users/a/profile/x.jpg');
      await repository.setDisplayName('Mia');
      expect(
        await repository.watch().first,
        const UserProfile(
          displayName: 'Mia',
          photoPath: 'users/a/profile/x.jpg',
        ),
      );
      await repository.setPhoto(null);
      final data = (await firestore.doc('users/a').get()).data()!;
      expect(data.keys, {'displayName', 'photoPath', 'updatedAt'});
      expect(data['photoPath'], isNull);
    });

    test('ein Bild allein legt kein halbes Profil an', () async {
      await expectLater(
        repository.setPhoto('x'),
        throwsA(const Failure.notFound()),
      );
    });
  });

  group('confirmedProfiles', () {
    late StreamController<_Snapshot> snapshots;
    late List<Object?> events;

    // Läuft in Testzeit, deshalb als Widget-Test.
    void check(String name, Future<void> Function(WidgetTester tester) body) =>
        testWidgets(name, (tester) async {
          snapshots = StreamController();
          events = [];
          final subscription = confirmedProfiles(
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
      snapshots.add((profile: null, isFromCache: true));
      await tester.pump(const Duration(seconds: 7));
      expect(events, isEmpty);
      snapshots.add((profile: null, isFromCache: false));
      await tester.pump(const Duration(seconds: 10));
      expect(events, [null]);
    });

    check('ein Profil aus dem Cache gilt sofort', (tester) async {
      snapshots.add((profile: erik, isFromCache: true));
      await tester.pump(const Duration(seconds: 10));
      expect(events, [erik]);
    });

    check('ohne Antwort meldet es einmal fehlendes Netz und läuft weiter', (
      tester,
    ) async {
      await tester.pump(const Duration(seconds: 8));
      expect(events, [const Failure.network()]);
      snapshots.add((profile: null, isFromCache: true));
      await tester.pump(const Duration(seconds: 20));
      expect(events, hasLength(1));
      snapshots.add((profile: erik, isFromCache: false));
      await tester.pump();
      expect(events.last, erik);
    });

    check('Metadaten allein lösen nichts aus', (tester) async {
      snapshots
        ..add((profile: erik, isFromCache: true))
        ..add((profile: erik, isFromCache: false));
      await tester.pump();
      expect(events, [erik]);
    });

    check('Fehler beenden das Warten', (tester) async {
      snapshots.addError(const Failure.permission());
      await tester.pump(const Duration(seconds: 10));
      expect(events, [const Failure.permission()]);
    });
  });
}
