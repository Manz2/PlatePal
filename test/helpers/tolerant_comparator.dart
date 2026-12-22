import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bildvergleich, der bis zu [tolerance] abweichende Pixel zulässt.
class TolerantComparator extends LocalFileComparator {
  TolerantComparator(Uri basedir) : super(basedir.resolve('test.dart'));

  /// Anteil der Pixel, der abweichen darf.
  static const tolerance = 0.005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
