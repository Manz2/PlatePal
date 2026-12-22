import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/core/images/image_compressor.dart';

void main() {
  test('die lange Kante erreicht genau das Ziel, egal wie gedreht', () {
    expect(compressedShortSide(4000, 3000, 1600), 1200);
    expect(compressedShortSide(3000, 4000, 1600), 1200);
    expect(compressedShortSide(2000, 2000, 400), 400);
  });

  test('kleine Bilder werden nicht vergrößert', () {
    expect(compressedShortSide(800, 600, 1600), 600);
  });

  test('extreme Panoramen ergeben nie null', () {
    expect(compressedShortSide(20000, 5, 400), 1);
  });

  test('IDs passen in einen Pfad', () {
    expect(newImageId(Random(1)), matches(RegExp(r'^[A-Za-z0-9]{20}$')));
    expect(newImageId(), isNot(newImageId()));
  });
}
