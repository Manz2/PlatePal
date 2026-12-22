import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/images/image_picking.dart';

/// Kamera und Galerie mit festen Antworten. [failure] lässt jeden Aufruf
/// scheitern, [calls] protokolliert sie.
class FakeImagePicking implements ImagePicking {
  String? photo;
  String? galleryImage;
  List<String> galleryImages = const [];
  List<String> lost = const [];
  Failure? failure;
  final calls = <String>[];

  Future<T> _answer<T>(String call, T answer) async {
    calls.add(call);
    if (failure case final failure?) throw failure;
    return answer;
  }

  @override
  Future<String?> takePhoto() => _answer('takePhoto', photo);

  @override
  Future<String?> pickImage() => _answer('pickImage', galleryImage);

  @override
  Future<List<String>> pickImages({required int limit}) =>
      _answer('pickImages $limit', galleryImages.take(limit).toList());

  @override
  Future<List<String>> lostImages() async {
    final images = lost;
    lost = const [];
    return images;
  }
}
