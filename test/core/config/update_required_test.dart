import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/config/app_version.dart';
import 'package:platepal/core/config/update_required.dart';
import 'package:platepal/core/error/app_logger.dart';
import 'package:platepal/core/firebase/firebase_providers.dart';

import '../../helpers/recording_logger.dart';

void main() {
  test('Versionen lesen und vergleichen', () {
    String? read(String text) => AppVersion.tryParse(text)?.toString();
    expect(read('3'), '3.0.0');
    expect(read(' v3.1 '), '3.1.0');
    expect(read('3.1.2+45'), '3.1.2');
    expect(read('3.1.2-beta.1'), '3.1.2');
    for (final text in ['', 'neu', '3.x', '3.1.2.4', '-1']) {
      expect(read(text), isNull, reason: text);
    }
    expect(const AppVersion(3, 9) < const AppVersion(3, 10), isTrue);
    expect(const AppVersion(3, 0, 1) < const AppVersion(3), isFalse);
    expect(const AppVersion(3) < const AppVersion(3), isFalse);
  });

  group('isUpdateRequired', () {
    bool check(
      Map<String, dynamic>? config, {
      AppVersion? installed = const AppVersion(3),
      TargetPlatform platform = TargetPlatform.android,
    }) => isUpdateRequired(
      config: config,
      installed: installed,
      platform: platform,
    );

    test('je Plattform', () {
      const config = {'minVersionIos': '3.1.0', 'minVersionAndroid': '3.0.0'};
      expect(check(config), isFalse);
      expect(check(config, platform: TargetPlatform.iOS), isTrue);
    });

    test('sperrt nie auf Verdacht', () {
      expect(check(null), isFalse);
      expect(check({}), isFalse);
      expect(check({'minVersionAndroid': 'bald'}), isFalse);
      expect(check({'minVersionAndroid': 4}), isFalse);
      expect(check({'minVersionAndroid': '4'}, installed: null), isFalse);
    });
  });

  group('updateRequiredProvider', () {
    Future<bool> read(FirebaseFirestore Function() firestore) {
      final container = ProviderContainer.test(
        overrides: [
          appLoggerProvider.overrideWithValue(RecordingLogger()),
          firestoreProvider.overrideWith((_) => firestore()),
          installedVersionProvider.overrideWith((_) => const AppVersion(3)),
        ],
      );
      return container.read(updateRequiredProvider.future);
    }

    test('ohne Dokument keine Sperre', () async {
      expect(await read(FakeFirebaseFirestore.new), isFalse);
    });

    test('mit neuerer Mindestversion gesperrt', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.doc('config/app').set({'minVersionAndroid': '3.0.1'});
      expect(await read(() => firestore), isTrue);
    });

    test('Fehler sperren nicht', () async {
      expect(await read(() => throw StateError('kein Firebase')), isFalse);
    });
  });
}
