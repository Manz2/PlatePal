import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/images/image_picking.dart';
import '../domain/imported_recipe.dart';

part 'import_photos.g.dart';

/// Ausgewählte Fotos auf dem Weg zur Seite „Dein Rezept wird abgetippt“.
@Riverpod(keepAlive: true)
class ImportPhotos extends _$ImportPhotos {
  @override
  List<String> build() => const [];

  /// Öffnet die Kamera. Hat Android die App bei der letzten Aufnahme beendet,
  /// kommt stattdessen dieses Foto. `false` beim Abbrechen.
  Future<bool> fromCamera() => _pick((picking) async {
    final lost = await picking.lostImages();
    if (lost.isNotEmpty) return lost.take(ImportSource.maxPhotos).toList();
    return [?await picking.takePhoto()];
  });

  /// Bis zu [ImportSource.maxPhotos] Bilder. `false` beim Abbrechen.
  Future<bool> fromGallery() =>
      _pick((picking) => picking.pickImages(limit: ImportSource.maxPhotos));

  Future<bool> _pick(
    Future<List<String>> Function(ImagePicking picking) pick,
  ) async {
    final paths = await pick(ref.read(imagePickingProvider));
    if (paths.isEmpty) return false;
    state = paths;
    return true;
  }

  /// Gibt die Fotos genau einmal her.
  List<String> take() {
    final paths = state;
    if (paths.isNotEmpty) state = const [];
    return paths;
  }
}
