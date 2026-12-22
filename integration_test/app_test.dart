// Durchlauf der echten App gegen die Firebase-Emulatoren (Auth, Firestore und
// Storage mit den echten Regeln). Ersetzt sind nur die KI, weil sie Geld
// kostet, und Kamera und Galerie, weil ein Test sie nicht bedienen kann.
//
// Ausführen: docs/architecture/09-testing.md#durchlauf-im-emulator
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/crashlytics_user.dart';
import 'package:platepal/app/image_sync.dart';
import 'package:platepal/core/firebase/firebase_providers.dart';
import 'package:platepal/core/images/image_compressor.dart';
import 'package:platepal/core/images/image_picking.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/features/recipe_import/application/recipe_import_providers.dart';
import 'package:platepal/features/recipe_import/domain/imported_recipe.dart';
import 'package:platepal/features/recipe_import/domain/recipe_import_repository.dart';

import 'support/emulator_firebase.dart';
import 'support/walkthrough.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Durchlauf: vom neuen Konto bis zum Löschen', (tester) async {
    final firebase = await EmulatorFirebase.connect();
    await firebase.auth.signOut();
    final prefs = await createSharedPreferences();
    await prefs.clear();
    // Der Android-Emulator spricht Englisch.
    await prefs.setString(DeviceSettingsKeys.language, AppLanguage.de.name);
    final photo = await _createPhoto();
    final app = firebase.firestore.app;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          imageStoreProvider.overrideWith(createImageStore),
          crashlyticsUserSyncProvider.overrideWith((ref) {}),
          firebaseAuthProvider.overrideWithValue(firebase.auth),
          firestoreProvider.overrideWith(
            (ref) => EmulatorFirebase.connectFirestore(app),
          ),
          firebaseStorageProvider.overrideWithValue(firebase.storage),
          imagePickingProvider.overrideWithValue(_FixedPhoto(photo.path)),
          recipeImportRepositoryProvider.overrideWithValue(
            const _FixedImport(),
          ),
        ],
        child: const App(),
      ),
    );

    await Walkthrough(
      tester,
      _EmulatorBackend(binding, tester, firebase),
      // Eigene Adresse je Lauf, falls die Emulatoren weiterlaufen.
      email: 'e2e-${DateTime.now().microsecondsSinceEpoch}@example.test',
    ).run();
  }, timeout: const Timeout(Duration(minutes: 15)));
}

/// Größe des Testfotos, größer als alles, was die App speichert.
const _photoSize = ui.Size(2400, 1800);

/// Legt ein Foto auf dem Gerät ab, so groß wie aus der Kamera.
Future<File> _createPhoto() async {
  final asset = await rootBundle.load('assets/images/pizza.jpg');
  final codec = await ui.instantiateImageCodec(asset.buffer.asUint8List());
  final source = (await codec.getNextFrame()).image;
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImageRect(
    source,
    ui.Rect.fromLTWH(0, 0, source.width.toDouble(), source.height * 0.75),
    ui.Offset.zero & _photoSize,
    ui.Paint()..filterQuality = ui.FilterQuality.medium,
  );
  final image = await recorder.endRecording().toImage(
    _photoSize.width.toInt(),
    _photoSize.height.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(p.join((await getTemporaryDirectory()).path, 'foto.png'));
  await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
  return file;
}

final class _FixedPhoto implements ImagePicking {
  const _FixedPhoto(this._path);

  final String _path;

  @override
  Future<String?> takePhoto() async => _path;

  @override
  Future<String?> pickImage() async => _path;

  @override
  Future<List<String>> pickImages({required int limit}) async => [_path];

  @override
  Future<List<String>> lostImages() async => const [];
}

final class _FixedImport implements RecipeImportRepository {
  const _FixedImport();

  @override
  Future<ImportedRecipe> import(ImportSource source) =>
      Future.delayed(const Duration(seconds: 3), () => walkthroughImport);
}

/// Prüft gegen die Emulatoren, nie gegen den lokalen Cache.
final class _EmulatorBackend implements WalkthroughBackend {
  _EmulatorBackend(this._binding, this._tester, this._firebase);

  final IntegrationTestWidgetsFlutterBinding _binding;
  final WidgetTester _tester;
  final EmulatorFirebase _firebase;
  var _converted = false;

  static const _patience = Duration(seconds: 60);

  @override
  Future<void> confirmEmail(String email) => _firebase.confirmEmail(email);

  @override
  Future<void> expectStored(
    String title, {
    required bool favorite,
    required bool cover,
  }) async {
    final data = await _until('„$title“ in Firestore', () async {
      final found = await _find(title);
      expect(found, hasLength(1));
      final data = found.single.data();
      expect(data['isFavorite'], favorite);
      return data;
    });
    expect(data['schemaVersion'], 1);
    if (!cover) {
      expect(data['cover'], isNull);
      return;
    }
    final image = data['cover'] as Map<String, dynamic>;
    await _expectImage(image['path'] as String, imageMaxEdge);
    await _expectImage(image['thumbPath'] as String, thumbMaxEdge);
  }

  @override
  Future<void> expectNotStored(String title) => _until(
    '„$title“ nicht mehr in Firestore',
    () async => expect(await _find(title), isEmpty),
  );

  @override
  Future<void> expectDownloaded(String title) async {
    final cover =
        (await _find(title)).single.data()['cover'] as Map<String, dynamic>;
    final prefix = 'users/$_uid/';
    final root = (await getApplicationSupportDirectory()).path;
    final files = [
      for (final path in [cover['path'], cover['thumbPath']].cast<String>())
        File(
          p.join(root, 'images', _uid, 'files', path.substring(prefix.length)),
        ),
    ];
    await _until(
      'Titelbild wieder auf dem Gerät',
      () async => expect(files.any((file) => file.existsSync()), isTrue),
    );
  }

  /// Ein Bild darf fehlen, der Durchlauf geht trotzdem weiter.
  @override
  Future<void> screenshot(String name) async {
    try {
      if (!_converted) {
        await _binding.convertFlutterSurfaceToImage();
        _converted = true;
      }
      await _tester.pump();
      await _binding.takeScreenshot(name).timeout(const Duration(seconds: 30));
    } on Object catch (error) {
      debugPrint('Bildschirmfoto „$name“ fehlt: $error');
    }
  }

  String get _uid => _firebase.auth.currentUser!.uid;

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _find(
    String title,
  ) async {
    final recipes = await _firebase.firestore
        .collection('users/$_uid/recipes')
        .where('title', isEqualTo: title)
        .get(const GetOptions(source: Source.server));
    return recipes.docs;
  }

  /// Das Bild liegt als JPEG im Storage-Emulator und wurde wirklich
  /// verkleinert.
  Future<void> _expectImage(String path, int longestEdge) async {
    final ref = _firebase.storage.ref(path);
    final metadata = await _until('$path in Storage', ref.getMetadata);
    expect(metadata.contentType, 'image/jpeg', reason: path);
    final bytes = await ref.getData();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes!);
    final image = await ui.ImageDescriptor.encoded(buffer);
    // Auf ein Pixel genau, denn das Plugin rundet.
    expect(image.width, closeTo(longestEdge, 1), reason: path);
    expect(
      image.height,
      closeTo(longestEdge * _photoSize.height / _photoSize.width, 1),
      reason: path,
    );
    image.dispose();
    buffer.dispose();
  }

  /// Wiederholt [check], bis er durchläuft. Schreiben und Hochladen laufen in
  /// der App im Hintergrund.
  Future<T> _until<T>(String what, Future<T> Function() check) async {
    final watch = Stopwatch()..start();
    while (true) {
      Object failure;
      try {
        return await check();
      } on TestFailure catch (error) {
        failure = error.message ?? error;
      } on FirebaseException catch (error) {
        failure = error;
      }
      if (watch.elapsed > _patience) {
        fail('$what: nach ${_patience.inSeconds} s noch nicht. $failure');
      }
      await _tester.pump(const Duration(milliseconds: 300));
    }
  }
}
