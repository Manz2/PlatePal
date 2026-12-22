import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/features/settings/data/firestore_user_profile_repository.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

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
}
