import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Läuft auf dem Rechner und legt die Bildschirmfotos aus dem Emulator ab.
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [_]) async {
    final file = File('build/screenshots/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
    return true;
  },
  // Die Antwort enthält alle Bilder als Zahlen und taugt nicht als Datei.
  responseDataCallback: null,
);
