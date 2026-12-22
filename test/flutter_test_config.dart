import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/tolerant_comparator.dart';

/// Lädt die echte Schrift und lässt bei Bildvergleichen winzige Abweichungen
/// zu (Kantenglättung je nach Rechner).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  _ShadowBinding();
  final font = FontLoader('Gabarito')
    ..addFont(
      File('assets/fonts/Gabarito.ttf')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  await font.load();
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = TolerantComparator(local.basedir);
  }
  await testMain();
}

/// Zeichnet Schatten weich wie auf dem Gerät statt als harte Flächen.
class _ShadowBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
