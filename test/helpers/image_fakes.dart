import 'dart:async';
import 'dart:io';

import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_compressor.dart';
import 'package:platepal/core/images/remote_images.dart';

/// Schreibt statt eines JPEGs den Namen der Quelle und die Kantenlänge.
class FakeImageCompressor implements ImageCompressor {
  Exception? error;

  /// Hält nach dem Schreiben an.
  Completer<void>? gate;

  @override
  Future<void> compress({
    required String source,
    required String target,
    required int maxEdge,
  }) async {
    if (error case final error?) throw error;
    await File(target).writeAsString('$source@$maxEdge');
    if (gate case final gate?) await gate.future;
  }
}

/// Cloud Storage im Speicher. [failures] lässt einzelne Pfade scheitern,
/// [offline] alles; [gate] hält Übertragungen an.
class FakeRemoteImages implements RemoteImages {
  final files = <String, String>{};
  final uploads = <String>[];
  final downloads = <String>[];
  final deleted = <String>[];
  final failures = <String, Failure>{};
  var offline = false;
  Completer<void>? gate;

  Future<void> _enter(String path) async {
    if (gate case final gate?) await gate.future;
    if (offline) throw const Failure.network();
    if (failures[path] case final failure?) throw failure;
  }

  @override
  Future<void> upload(String path, File file) async {
    uploads.add(path);
    final content = file.readAsStringSync();
    await _enter(path);
    files[path] = content;
  }

  @override
  Future<void> download(String path, File target) async {
    downloads.add(path);
    await _enter(path);
    final content = files[path];
    if (content == null) throw const Failure.notFound();
    await target.writeAsString(content);
  }

  @override
  Future<void> delete(String path) async {
    await _enter(path);
    deleted.add(path);
    if (files.remove(path) == null) throw const Failure.notFound();
  }
}
