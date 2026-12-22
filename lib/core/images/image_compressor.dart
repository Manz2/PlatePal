import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'image_compressor.g.dart';

/// Längste Kante gespeicherter Bilder (docs/architecture/03-data-model.md).
const imageMaxEdge = 1600;
const thumbMaxEdge = 400;

/// Verkleinert Bilder auf dem Gerät.
abstract interface class ImageCompressor {
  /// Schreibt [source] als JPEG mit höchstens [maxEdge] Pixeln Kantenlänge
  /// nach [target], aufrecht gedreht und ohne EXIF-Daten.
  Future<void> compress({
    required String source,
    required String target,
    required int maxEdge,
  });
}

@Riverpod(keepAlive: true)
ImageCompressor imageCompressor(Ref ref) => const NativeImageCompressor();

final class NativeImageCompressor implements ImageCompressor {
  const NativeImageCompressor();

  static const _quality = 85;

  @override
  Future<void> compress({
    required String source,
    required String target,
    required int maxEdge,
  }) async {
    final side = await _minSide(source, maxEdge);
    final result = await FlutterImageCompress.compressAndGetFile(
      source,
      target,
      minWidth: side,
      minHeight: side,
      quality: _quality,
    );
    if (result == null) {
      throw FileSystemException('Bild nicht verkleinert', target);
    }
  }

  Future<int> _minSide(String source, int maxEdge) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(source);
    try {
      final image = await ui.ImageDescriptor.encoded(buffer);
      final side = compressedShortSide(image.width, image.height, maxEdge);
      image.dispose();
      return side;
    } finally {
      buffer.dispose();
    }
  }
}

/// Das Plugin begrenzt die kurze Kante, nicht die lange. Liefert deren Länge,
/// wenn die lange [maxEdge] erreicht; unabhängig von der EXIF-Drehung.
int compressedShortSide(int width, int height, int maxEdge) {
  final long = max(width, height);
  final short = min(width, height);
  return long <= maxEdge ? short : max(1, short * maxEdge ~/ long);
}

/// Zufällige ID für Bild- und Importpfade, ohne Netz vergeben.
String newImageId([Random? random]) {
  const letters =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  final source = random ?? Random.secure();
  return List.generate(20, (_) => letters[source.nextInt(62)]).join();
}
