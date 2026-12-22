import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';
import 'package:platepal/features/settings/application/profile_actions.dart';
import 'package:platepal/features/settings/application/user_profile_providers.dart';
import 'package:platepal/features/settings/domain/user_profile.dart';

import '../../../helpers/fake_image_picking.dart';
import '../../../helpers/fakes.dart';

class _RejectingProfile extends FakeUserProfileRepository {
  @override
  Future<void> setDisplayName(String name) async =>
      throw const Failure.permission();
}

void main() {
  late FakeUserProfileRepository profile;
  late FakeImageStore images;
  late FakeImagePicking picking;

  Future<ProviderContainer> start() async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(const AuthUser(uid: 'uid', emailVerified: true)),
        ),
        userProfileRepositoryProvider.overrideWithValue(profile),
        imageStoreProvider.overrideWithValue(images),
        imagePickingProvider.overrideWithValue(picking),
      ],
    );
    addTearDown(container.dispose);
    container.listen(profileActionsProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  setUp(() {
    profile = FakeUserProfileRepository(const UserProfile(displayName: 'Erik'));
    images = FakeImageStore();
    picking = FakeImagePicking()
      ..photo = 'bowl.jpg'
      ..galleryImage = 'bowl.jpg';
  });

  ProfileActions actions(ProviderContainer container) =>
      container.read(profileActionsProvider.notifier);

  test('rename trims the name', () async {
    final container = await start();

    actions(container).rename('  Erika ');

    expect(profile.profile.value?.displayName, 'Erika');
  });

  test('a new photo goes into the store and the profile', () async {
    final container = await start();

    await actions(container).changePhoto(PhotoSource.camera);

    expect(picking.calls, ['takePhoto']);
    expect(images.added, ['bowl.jpg']);
    expect(profile.profile.value?.photoPath, 'bowl.jpg');
    expect(container.read(profileActionsProvider).addingPhoto, isFalse);
  });

  test('cancelling the picker changes nothing', () async {
    final container = await start();
    picking.galleryImage = null;

    await actions(container).changePhoto(PhotoSource.gallery);

    expect(images.added, isEmpty);
    expect(container.read(profileActionsProvider).problem, isNull);
  });

  test('a photo that cannot be stored is reported', () async {
    final container = await start();
    images.addError = const Failure.network();

    await actions(container).changePhoto(PhotoSource.gallery);

    expect(
      container.read(profileActionsProvider).problem,
      ProfileProblem.photo,
    );
    expect(profile.profile.value?.photoPath, isNull);
  });

  test('a rejected write is reported', () async {
    profile = _RejectingProfile();
    final container = await start();

    actions(container).rename('Erika');
    await pumpEventQueue();

    expect(container.read(profileActionsProvider).problem, ProfileProblem.save);
  });
}
