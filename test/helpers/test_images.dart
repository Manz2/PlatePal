import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lädt alle Testbilder und das Bild der Anmeldeseite in den Bild-Cache.
///
/// Muss vor `pumpWidget` laufen: Ein Bild, das erst in der künstlichen Zeit des
/// Tests zu laden beginnt, wird dort nie fertig. Screens dürfen deshalb kein
/// `cacheWidth` setzen, sonst passt der Cache-Schlüssel nicht.
Future<void> preloadTestImages(WidgetTester tester) =>
    tester.runAsync(() async {
      final files = Directory('test/fixtures/images')
          .listSync()
          .whereType<File>();
      await Future.wait([
        for (final file in files)
          _load(FileImage(file), ImageConfiguration.empty),
        _load(
          const AssetImage('assets/images/pizza.jpg'),
          ImageConfiguration(devicePixelRatio: tester.view.devicePixelRatio),
        ),
      ]);
    });

Future<void> _load(ImageProvider provider, ImageConfiguration configuration) {
  final done = Completer<void>();
  final stream = provider.resolve(configuration);
  late final ImageStreamListener listener;
  listener = ImageStreamListener((image, _) {
    image.dispose();
    stream.removeListener(listener);
    done.complete();
  }, onError: done.completeError);
  stream.addListener(listener);
  return done.future;
}
