import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/cloud_image_store.dart';
import 'package:platepal/core/images/signed_out_image_store.dart';
import 'package:platepal/core/images/stored_image.dart';

import '../../helpers/image_fakes.dart';
import '../../helpers/recording_logger.dart';

void main() {
  late Directory root;
  late FakeRemoteImages remote;
  late FakeImageCompressor compressor;
  late RecordingLogger logger;
  var nextId = 0;

  setUp(() {
    root = Directory.systemTemp.createTempSync('images');
    remote = FakeRemoteImages();
    compressor = FakeImageCompressor();
    logger = RecordingLogger();
    nextId = 0;
  });
  tearDown(() => root.deleteSync(recursive: true));

  CloudImageStore open({
    String uid = 'a',
    Duration backoff = const Duration(hours: 1),
    int cacheLimitBytes = 1000000,
  }) {
    final store = CloudImageStore(
      uid: uid,
      directory: () async => root,
      compressor: compressor,
      remote: remote,
      logger: logger,
      newId: () => 'i${nextId++}',
      backoff: (_) => backoff,
      cacheLimitBytes: cacheLimitBytes,
    );
    addTearDown(store.dispose);
    return store;
  }

  const image = StoredImage(
    path: 'users/a/recipes/r/i0.jpg',
    thumbPath: 'users/a/recipes/r/i0_thumb.jpg',
  );
  Future<StoredImage> add(
    CloudImageStore store, {
    String folder = 'recipes/r',
  }) => store.add(localPath: 'foto', folder: folder);
  Future<Set<String>> pending(CloudImageStore store) =>
      store.watchPending().first;
  Future<void> uploaded(CloudImageStore store) =>
      store.watchPending().firstWhere((paths) => paths.isEmpty);
  Future<void> eventually(bool Function() condition) async {
    while (!condition()) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  group('add', () {
    test('legt Bild und Vorschau ab und lädt beide hoch', () async {
      final store = open();
      expect(await add(store), image);
      await uploaded(store);
      expect(remote.files, {
        image.path: 'foto@1600',
        image.thumbPath: 'foto@400',
      });
      expect(remote.uploads, hasLength(2));
    });

    test('Profilbild gibt es nur in 400 px', () async {
      final store = open();
      final photo = await add(store, folder: 'profile');
      expect(photo.path, 'users/a/profile/i0.jpg');
      expect(photo.thumbPath, photo.path);
      await uploaded(store);
      expect(remote.files, {photo.path: 'foto@400'});
    });

    test('andere Ordner sind ein Programmierfehler', () {
      final store = open();
      for (final folder in ['users/a/profile', 'recipes', 'recipes/r/x', '']) {
        expect(() => add(store, folder: folder), throwsArgumentError);
      }
    });

    test('unlesbare Quelle hinterlässt nichts', () async {
      final store = open();
      compressor.error = const FileSystemException('kaputt');
      await expectLater(add(store), throwsA(isA<UnexpectedFailure>()));
      expect(await pending(store), isEmpty);
      expect(remote.uploads, isEmpty);
    });
  });

  group('Warteschlange', () {
    test('ohne Netz ist das Bild sichtbar und wartet', () async {
      remote.offline = true;
      final store = open();
      await add(store);
      expect(await pending(store), {image.path, image.thumbPath});
      expect(await (await store.file(image.path)).readAsString(), 'foto@1600');
      expect(remote.downloads, isEmpty);

      remote.offline = false;
      await store.resume();
      expect(await pending(store), isEmpty);
      expect(remote.files.keys, {image.path, image.thumbPath});
    });

    test('übersteht einen Neustart', () async {
      remote.offline = true;
      final first = open();
      await add(first);
      await first.resume();
      first.dispose();

      remote.offline = false;
      final second = open();
      expect(await pending(second), {image.path, image.thumbPath});
      await second.resume();
      expect(await pending(second), isEmpty);

      final uploads = remote.uploads.length;
      second.dispose();
      final third = open();
      await third.resume();
      expect(remote.uploads, hasLength(uploads), reason: 'kein Doppel-Upload');
    });

    test('versucht es nach einer Pause von selbst erneut', () async {
      remote.offline = true;
      final store = open(backoff: const Duration(milliseconds: 5));
      await add(store);
      await eventually(() => remote.uploads.length >= 3);
      remote.offline = false;
      await uploaded(store);
      expect(remote.files, hasLength(2));
    });

    test('gleichzeitiges Fortsetzen lädt nichts doppelt', () async {
      final gate = remote.gate = Completer();
      final store = open();
      await add(store);
      final runs = [store.resume(), store.resume(), store.resume()];
      gate.complete();
      await Future.wait(runs);
      expect(remote.uploads, hasLength(2));
    });

    test('ein neues Bild während des Uploads kommt noch mit', () async {
      final gate = remote.gate = Completer();
      final store = open();
      await add(store);
      await add(store);
      gate.complete();
      await uploaded(store);
      expect(remote.files, hasLength(4));
    });

    test('ein gestörtes Bild hält die anderen nicht auf', () async {
      remote.failures[image.thumbPath] = const Failure.unexpected(
        'x',
        StackTrace.empty,
      );
      final store = open();
      await add(store);
      await store.resume();
      expect(await pending(store), {image.thumbPath});
      expect(remote.files.keys, {image.path});
    });

    test('endgültig abgelehnte Bilder fallen gemeldet heraus', () async {
      remote.offline = true;
      final store = open();
      await add(store);
      await store.resume();
      remote
        ..offline = false
        ..failures[image.path] = const Failure.permission();

      await store.resume();
      expect(await pending(store), {image.path});
      expect(logger.errors, isEmpty);
      await store.resume();
      await store.resume();
      expect(await pending(store), isEmpty);
      expect(logger.errors, ['Bild vom Server abgelehnt']);
    });

    test('fehlt die Datei, blockiert der Eintrag nicht', () async {
      remote.offline = true;
      final store = open();
      await add(store);
      await store.resume();
      File(p.join(root.path, 'a/files/recipes/r/i0.jpg')).deleteSync();
      remote.offline = false;
      await store.resume();
      expect(await pending(store), isEmpty);
      expect(logger.errors, ['Bild für den Upload fehlt']);
    });

    test('kaputte Datei wird gemeldet und ersetzt', () async {
      File(p.join(root.path, 'a/uploads.json'))
        ..createSync(recursive: true)
        ..writeAsStringSync('[kaputt');
      final store = open();
      expect(await pending(store), isEmpty);
      expect(logger.errors, hasLength(1));
      await add(store);
      await uploaded(store);
    });
  });

  group('file', () {
    test('lädt parallel nur einmal und danach nie wieder', () async {
      remote.files[image.path] = 'server';
      final store = open();
      final files = await Future.wait([
        store.file(image.path),
        store.file(image.path),
      ]);
      expect(files.first.readAsStringSync(), 'server');
      expect(remote.downloads, [image.path]);

      remote.offline = true;
      store.dispose();
      expect((await open().file(image.path)).readAsStringSync(), 'server');
    });

    test('ein Fehler lässt keine halbe Datei zurück', () async {
      final store = open();
      await expectLater(
        store.file(image.path),
        throwsA(const Failure.notFound()),
      );
      remote.files[image.path] = 'jetzt da';
      expect((await store.file(image.path)).readAsStringSync(), 'jetzt da');
    });

    test('fremde Konten und Ausbrüche sind tabu', () async {
      final store = open();
      for (final path in [
        'users/b/recipes/r/x.jpg',
        'users/a/../b/x.jpg',
        '/etc/passwd',
      ]) {
        await expectLater(
          store.file(path),
          throwsA(const Failure.permission()),
        );
      }
      expect(remote.downloads, isEmpty);
    });

    test('über der Grenze weicht das am längsten Ungenutzte', () async {
      String path(String id) => 'users/a/recipes/r/$id.jpg';
      File local(String id) =>
          File(p.join(root.path, 'a/files/recipes/r/$id.jpg'));
      for (final id in ['x', 'y', 'z']) {
        remote.files[path(id)] = '0123456789';
      }
      final store = open(cacheLimitBytes: 25);
      await store.file(path('x'));
      await store.file(path('y'));
      local('x').setLastModifiedSync(DateTime(2020));
      local('y').setLastModifiedSync(DateTime(2021));
      // Erneut genutzt: „y“ ist jetzt das älteste.
      await store.file(path('x'));
      await store.file(path('z'));
      await eventually(() => !local('y').existsSync());
      expect(local('x').existsSync(), isTrue);
      expect(local('z').existsSync(), isTrue);
    });

    test('nicht hochgeladene Bilder bleiben auch über der Grenze', () async {
      remote.offline = true;
      final store = open(cacheLimitBytes: 1);
      await add(store);
      await add(store);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final files = Directory(p.join(root.path, 'a/files'))
          .listSync(recursive: true)
          .whereType<File>();
      expect(files, hasLength(4));
    });

    test('ein gerade entstehendes Bild wird nicht weggeräumt', () async {
      File local(String name) => File(p.join(root.path, 'a/files', name));
      const other = 'users/a/recipes/r/anderes.jpg';
      remote.files[other] = 'schon auf dem Server';
      final gate = compressor.gate = Completer();
      final store = open(cacheLimitBytes: 1);
      final adding = add(store);
      final thumb = local('recipes/r/i0_thumb.jpg');
      await eventually(thumb.existsSync);

      // Der Download stößt das Aufräumen an.
      await store.file(other);
      await eventually(() => !local('recipes/r/anderes.jpg').existsSync());
      expect(thumb.existsSync(), isTrue);

      gate.complete();
      await adding;
      await uploaded(store);
      expect(remote.files.keys, containsAll([image.path, image.thumbPath]));
    });
  });

  group('discard', () {
    test('wartendes Bild verschwindet, ohne je hochzuladen', () async {
      remote.offline = true;
      final store = open();
      await add(store);
      await store.resume();
      await store.discard(image);
      expect(await pending(store), isEmpty);
      remote.offline = false;
      await store.resume();
      expect(remote.files, isEmpty);
      await expectLater(
        store.file(image.path),
        throwsA(const Failure.notFound()),
      );
    });

    test('hochgeladenes Bild wird auch auf dem Server gelöscht', () async {
      final store = open();
      await add(store);
      await uploaded(store);
      await store.discard(image);
      await eventually(() => remote.files.isEmpty);
    });

    test('während des Uploads bleibt nichts auf dem Server', () async {
      final gate = remote.gate = Completer();
      final store = open();
      await add(store);
      await eventually(() => remote.uploads.isNotEmpty);
      await store.discard(image);
      gate.complete();
      await eventually(() => remote.deleted.isNotEmpty);
      expect(remote.files, isEmpty);
      expect(remote.uploads, hasLength(1));
    });
  });

  group('Abmelden', () {
    test('clear löscht Dateien und Warteschlange dieses Kontos', () async {
      remote.offline = true;
      final other = open(uid: 'b');
      await add(other);
      final store = open();
      await add(store);
      await store.clear();
      expect(await pending(store), isEmpty);
      expect(Directory(p.join(root.path, 'a/files')).existsSync(), isFalse);
      expect(await pending(open()), isEmpty);
      expect(await pending(open(uid: 'b')), hasLength(2));
    });

    test('ein laufender Download schreibt danach nichts mehr', () async {
      remote.files[image.path] = 'server';
      final gate = remote.gate = Completer();
      final store = open();
      final download = store.file(image.path);
      final failed = expectLater(download, throwsA(isA<Failure>()));
      await eventually(() => remote.downloads.isNotEmpty);
      await store.clear();
      gate.complete();
      await failed;
      expect(Directory(p.join(root.path, 'a/files')).existsSync(), isFalse);
    });

    test('nach dispose laufen keine Wiederholungen', () async {
      remote.offline = true;
      final store = open(backoff: const Duration(milliseconds: 1));
      await add(store);
      await store.resume();
      store.dispose();
      final uploads = remote.uploads.length;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(remote.uploads, hasLength(uploads));
    });

    test('ohne Konto räumt clear alles weg, mehr geht nicht', () async {
      remote.offline = true;
      final store = open();
      await add(store);
      store.dispose();
      final signedOut = SignedOutImageStore(() async => root);
      expect(await signedOut.watchPending().first, isEmpty);
      await expectLater(
        signedOut.file(image.path),
        throwsA(const Failure.permission()),
      );
      await signedOut.clear();
      expect(root.existsSync(), isFalse);
      root.createSync();
    });
  });

  test('Pausen wachsen bis zehn Minuten', () {
    expect(uploadBackoff(0), const Duration(seconds: 5));
    expect(uploadBackoff(3), const Duration(seconds: 40));
    expect(uploadBackoff(50), const Duration(minutes: 10));
  });
}
