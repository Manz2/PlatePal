import 'dart:async';
import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../error/failure.dart';
import '../firebase/firebase_failure.dart';
import '../firebase/firebase_providers.dart';

part 'remote_images.g.dart';

/// JPEG-Dateien in Cloud Storage. Wirft nur [Failure].
abstract interface class RemoteImages {
  Future<void> upload(String path, File file);

  Future<void> download(String path, File target);

  Future<void> delete(String path);
}

@Riverpod(keepAlive: true)
RemoteImages remoteImages(Ref ref) =>
    FirebaseRemoteImages(ref.watch(firebaseStorageProvider));

final class FirebaseRemoteImages implements RemoteImages {
  FirebaseRemoteImages(this._storage);

  final FirebaseStorage _storage;

  @override
  Future<void> upload(String path, File file) => _transfer(
    () => _storage
        .ref(path)
        .putFile(file, SettableMetadata(contentType: 'image/jpeg')),
    timeout: const Duration(minutes: 5),
  );

  @override
  Future<void> download(String path, File target) => _transfer(
    () => _storage.ref(path).writeToFile(target),
    timeout: const Duration(minutes: 1),
  );

  @override
  Future<void> delete(String path) =>
      _command(() => _storage.ref(path).delete());

  /// iOS und Android können eine Übertragung im Hintergrund liegen lassen;
  /// ohne Zeitlimit bliebe die Warteschlange daran hängen.
  Future<void> _transfer(Task Function() start, {required Duration timeout}) =>
      _command(() async {
        final task = start();
        try {
          await task.timeout(timeout);
        } on TimeoutException {
          task.cancel().ignore();
          throw const Failure.network();
        }
      });

  Future<void> _command(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (error, stack) {
      Error.throwWithStackTrace(
        // Eine abgelaufene Anmeldung ist keine endgültige Ablehnung.
        error.code == 'unauthenticated'
            ? Failure.auth(error.code)
            : failureFromFirebase(error, stack),
        stack,
      );
    }
  }
}
