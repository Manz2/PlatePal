import 'dart:io';

import '../error/failure.dart';
import 'image_store.dart';
import 'stored_image.dart';

/// [ImageStore] ohne Konto. Kann nur aufräumen.
final class SignedOutImageStore implements ImageStore {
  SignedOutImageStore(this._directory);

  final Future<Directory> Function() _directory;

  @override
  Future<StoredImage> add({
    required String localPath,
    required String folder,
  }) async => throw const Failure.permission();

  @override
  Future<File> file(String path) async => throw const Failure.permission();

  @override
  Stream<Set<String>> watchPending() => Stream.value(const {});

  @override
  Future<void> discard(StoredImage image) async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> clear() async {
    try {
      final directory = await _directory();
      if (directory.existsSync()) await directory.delete(recursive: true);
    } on FileSystemException catch (error, stack) {
      throw Failure.unexpected(error, stack);
    }
  }
}
