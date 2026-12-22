import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../error/failure.dart';

part 'image_picking.g.dart';

/// Kamera und Galerie. Alle Methoden liefern lokale Pfade; bricht der Nutzer
/// ab, `null` oder eine leere Liste. Fehlt die Erlaubnis, werfen sie
/// [Failure.permission].
abstract interface class ImagePicking {
  Future<String?> takePhoto();

  Future<String?> pickImage();

  /// Höchstens [limit] Bilder.
  Future<List<String>> pickImages({required int limit});

  /// Fotos, die verloren gingen, weil Android die App während der Aufnahme
  /// beendet hat. Jedes Foto kommt nur einmal.
  Future<List<String>> lostImages();
}

@Riverpod(keepAlive: true)
ImagePicking imagePicking(Ref ref) => DeviceImagePicking();

class DeviceImagePicking implements ImagePicking {
  DeviceImagePicking([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  /// Reicht für die 1.600 px, die App und KI brauchen, und hält Vorschauen klein.
  static const _maxEdge = 2400.0;

  final ImagePicker _picker;

  @override
  Future<String?> takePhoto() => _pick(ImageSource.camera);

  @override
  Future<String?> pickImage() => _pick(ImageSource.gallery);

  Future<String?> _pick(ImageSource source) => _guard(() async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: _maxEdge,
      maxHeight: _maxEdge,
    );
    return file?.path;
  });

  @override
  Future<List<String>> pickImages({required int limit}) => _guard(() async {
    // Das Paket verlangt für mehrere Bilder ein Limit ab 2.
    if (limit < 2) return [?await pickImage()];
    final files = await _picker.pickMultiImage(
      limit: limit,
      maxWidth: _maxEdge,
      maxHeight: _maxEdge,
    );
    // Ältere Systeme beachten das Limit nicht.
    return [for (final file in files.take(limit)) file.path];
  });

  @override
  Future<List<String>> lostImages() => _guard(() async {
    if (!Platform.isAndroid) return const [];
    final response = await _picker.retrieveLostData();
    return [for (final file in response.files ?? const <XFile>[]) file.path];
  });

  Future<T> _guard<T>(Future<T> Function() pick) async {
    try {
      return await pick();
    } on PlatformException catch (error, stackTrace) {
      throw switch (error.code) {
        'camera_access_denied' ||
        'camera_access_restricted' ||
        'photo_access_denied' ||
        'photo_access_restricted' => const Failure.permission(),
        _ => Failure.unexpected(error, stackTrace),
      };
    }
  }
}
