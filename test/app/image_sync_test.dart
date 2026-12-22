import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/image_sync.dart';
import 'package:platepal/core/error/app_logger.dart';
import 'package:platepal/core/images/cloud_image_store.dart';
import 'package:platepal/core/images/image_compressor.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/images/remote_images.dart';
import 'package:platepal/core/images/signed_out_image_store.dart';
import 'package:platepal/features/auth/application/auth_providers.dart';
import 'package:platepal/features/auth/domain/auth_user.dart';

import '../helpers/fakes.dart';
import '../helpers/image_fakes.dart';
import '../helpers/recording_logger.dart';

class _CountingStore extends FakeImageStore {
  var resumed = 0;

  @override
  Future<void> resume() async => resumed++;
}

void main() {
  testWidgets('setzt Uploads beim Start und bei der Rückkehr fort', (
    tester,
  ) async {
    final store = _CountingStore();
    final container = ProviderContainer.test(
      overrides: [imageStoreProvider.overrideWithValue(store)],
    )..listen(imageUploadsProvider, (_, _) {});
    expect(store.resumed, 1);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(store.resumed, 2);
    container.dispose();
  });

  test('jedes Konto bekommt seinen eigenen Store', () async {
    final auth = FakeAuthRepository();
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        imageStoreProvider.overrideWith(createImageStore),
        imageCompressorProvider.overrideWithValue(FakeImageCompressor()),
        remoteImagesProvider.overrideWithValue(FakeRemoteImages()),
        appLoggerProvider.overrideWithValue(RecordingLogger()),
      ],
    )..listen(imageStoreProvider, (_, _) {});
    ImageStore store() => container.read(imageStoreProvider);

    await pumpEventQueue();
    expect(store(), isA<SignedOutImageStore>());
    for (final uid in ['a', 'b']) {
      auth.user.value = AuthUser(uid: uid, emailVerified: true);
      await pumpEventQueue();
      expect((store() as CloudImageStore).uid, uid);
    }
    container.read(sessionClosingProvider.notifier).set(closing: true);
    expect(store(), isA<SignedOutImageStore>());
  });
}
