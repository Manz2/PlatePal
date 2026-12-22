import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kein iOS-Symbol hat einen Alphakanal', () {
    // Der App Store lehnt den Upload sonst ab.
    final icons = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.png'));
    expect(icons, isNotEmpty);
    for (final icon in icons) {
      final bytes = icon.readAsBytesSync();
      // Farbtyp im PNG-Kopf: 4 und 6 haben Alpha.
      expect(bytes[25], isNot(anyOf(4, 6)), reason: icon.path);
    }
  });
}
