import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'image_picking.g.dart';

/// Fotos aus Kamera und Galerie, als Pfade lokaler Dateien.
abstract interface class ImagePicking {
  /// `null`, wenn abgebrochen wurde.
  Future<String?> takePhoto();

  /// Leer, wenn abgebrochen wurde.
  Future<List<String>> pickFromGallery({int limit = 1});
}

@Riverpod(keepAlive: true)
ImagePicking imagePicking(Ref ref) => _ImagePickerPicking(ImagePicker());

final class _ImagePickerPicking implements ImagePicking {
  _ImagePickerPicking(this._picker);

  final ImagePicker _picker;

  @override
  Future<String?> takePhoto() async =>
      (await _picker.pickImage(source: ImageSource.camera))?.path;

  @override
  Future<List<String>> pickFromGallery({int limit = 1}) async {
    // `pickMultiImage` verlangt ein Limit von mindestens 2.
    if (limit == 1) {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      return [?file?.path];
    }
    final files = await _picker.pickMultiImage(limit: limit);
    return [for (final file in files.take(limit)) file.path];
  }
}
