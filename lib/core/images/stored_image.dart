import 'package:freezed_annotation/freezed_annotation.dart';

part 'stored_image.freezed.dart';

/// Ein Bild in Cloud Storage: Pfade statt Download-URLs
/// (docs/architecture/03-data-model.md#cloud-storage).
@freezed
abstract class StoredImage with _$StoredImage {
  const factory StoredImage({required String path, required String thumbPath}) =
      _StoredImage;
}
