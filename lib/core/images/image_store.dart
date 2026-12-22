import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'stored_image.dart';

part 'image_store.g.dart';

/// Bilder des angemeldeten Kontos (docs/adr/0006-bilder-in-cloud-storage.md).
///
/// Neue Bilder liegen sofort auf dem Gerät und warten in einer Warteschlange,
/// bis sie hochgeladen sind. Die App zeigt solange die lokale Datei.
abstract interface class ImageStore {
  /// Verkleinert die Datei [localPath], legt Bild und Vorschau unter [folder]
  /// ab und reiht den Upload ein. Braucht kein Netz.
  Future<StoredImage> add({required String localPath, required String folder});

  /// Lokale Datei zu einem Storage-Pfad, bei Bedarf heruntergeladen.
  Future<File> file(String path);

  /// Storage-Pfade, die noch auf den Upload warten.
  Stream<Set<String>> watchPending();

  /// Verwirft ein Bild, das in keinem Dokument steht.
  Future<void> discard(StoredImage image);

  /// Nimmt offene Uploads wieder auf.
  Future<void> resume();

  /// Löscht Dateien und Warteschlange auf diesem Gerät (Abmelden).
  Future<void> clear();
}

/// Bilder des angemeldeten Kontos.
@Riverpod(keepAlive: true)
ImageStore imageStore(Ref ref) =>
    throw UnimplementedError('imageStoreProvider ist noch nicht verdrahtet');

/// Datei zu einem Storage-Pfad.
@riverpod
Future<File> imageFile(Ref ref, String path) =>
    ref.watch(imageStoreProvider).file(path);

/// Storage-Pfade, die noch auf den Upload warten.
@Riverpod(keepAlive: true)
Stream<Set<String>> pendingImages(Ref ref) =>
    ref.watch(imageStoreProvider).watchPending();
