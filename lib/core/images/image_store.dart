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
  ///
  /// [folder] ist `recipes/{recipeId}` oder `profile`; `users/{uid}/` setzt der
  /// Store selbst davor. Die Pfade im Ergebnis sind vollständig und gehören so
  /// ins Dokument. Ein Profilbild gibt es nur in 400 px, dort sind beide Pfade
  /// gleich.
  Future<StoredImage> add({required String localPath, required String folder});

  /// Lokale Datei zu einem Storage-Pfad, bei Bedarf heruntergeladen.
  Future<File> file(String path);

  /// Storage-Pfade, die noch auf den Upload warten.
  Stream<Set<String>> watchPending();

  /// Verwirft ein Bild, das in keinem Dokument (mehr) steht. Klappt das
  /// Löschen auf dem Server nicht, räumt dort die tägliche Function auf.
  Future<void> discard(StoredImage image);

  /// Nimmt offene Uploads wieder auf.
  Future<void> resume();

  /// Löscht Dateien und Warteschlange auf diesem Gerät (Abmelden). Noch nicht
  /// hochgeladene Bilder sind danach verloren. Ist die Sitzung schon beendet,
  /// betrifft es alle Konten auf dem Gerät.
  Future<void> clear();
}

/// Bilder des angemeldeten Kontos. `core` kennt die Anmeldung nicht, deshalb
/// setzt `bootstrap.dart` die Umsetzung aus `app/image_sync.dart` ein.
@Riverpod(keepAlive: true)
ImageStore imageStore(Ref ref) =>
    throw UnimplementedError('imageStoreProvider: Override fehlt');

/// Datei zu einem Storage-Pfad.
@riverpod
Future<File> imageFile(Ref ref, String path) =>
    ref.watch(imageStoreProvider).file(path);

/// Storage-Pfade, die noch auf den Upload warten.
@Riverpod(keepAlive: true)
Stream<Set<String>> pendingImages(Ref ref) =>
    ref.watch(imageStoreProvider).watchPending();
