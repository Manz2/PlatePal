import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Prüft die Importgrenzen aus docs/architecture/02-structure-and-layers.md.
void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => p.posix.joinAll(p.split(file.path)))
      .where(
        (path) =>
            path.endsWith('.dart') &&
            !path.endsWith('.g.dart') &&
            !path.endsWith('.freezed.dart'),
      )
      .toList();

  Iterable<String> importsOf(String path) =>
      RegExp(
        r'''^(?:import|export)\s+'([^']+)'(?:\s+if[^;]*)?''',
        multiLine: true,
      ).allMatches(File(path).readAsStringSync()).map((match) {
        final uri = match[1]!;
        if (uri.contains(':')) {
          return uri.replaceFirst('package:platepal/', 'lib/');
        }
        return p.posix.normalize(p.posix.join(p.posix.dirname(path), uri));
      });

  void check(
    String rule, {
    required bool Function(String path) where,
    required bool Function(String path, String import) forbidden,
  }) => test(rule, () {
    final violations = [
      for (final path in files.where(where))
        for (final import in importsOf(path))
          if (forbidden(path, import)) '$path → $import',
    ];
    expect(violations, isEmpty);
  });

  bool isUi(String import) =>
      import.startsWith('package:flutter/') ||
      import.startsWith('package:material_ui/') ||
      import.startsWith('package:cupertino_ui/') ||
      import.startsWith('package:go_router/');
  bool isFirebase(String import) =>
      import.startsWith('package:firebase_') ||
      import.startsWith('package:cloud_');
  bool inLayer(String path, String layer) =>
      RegExp('^lib/features/[^/]+/$layer/').hasMatch(path);

  check(
    'domain kennt weder Flutter noch Firebase noch Riverpod',
    where: (path) => inLayer(path, 'domain'),
    forbidden: (_, import) =>
        isUi(import) ||
        isFirebase(import) ||
        import.contains('riverpod') ||
        inLayer(import, 'data') ||
        inLayer(import, 'application') ||
        inLayer(import, 'presentation'),
  );
  check(
    'data kennt keine Oberfläche',
    where: (path) => inLayer(path, 'data'),
    forbidden: (_, import) =>
        (isUi(import) && import != 'package:flutter/foundation.dart') ||
        inLayer(import, 'presentation'),
  );
  check(
    'application kennt keine Oberfläche',
    where: (path) => inLayer(path, 'application'),
    forbidden: (_, import) =>
        (isUi(import) && import != 'package:flutter/foundation.dart') ||
        inLayer(import, 'presentation') ||
        import.startsWith('lib/app/'),
  );
  check(
    'presentation greift nicht auf data oder Firebase zu',
    where: (path) => inLayer(path, 'presentation'),
    forbidden: (_, import) => isFirebase(import) || inLayer(import, 'data'),
  );
  check(
    'presentation nutzt aus app nur die Routen',
    where: (path) => inLayer(path, 'presentation'),
    forbidden: (_, import) =>
        import.startsWith('lib/app/') && import != 'lib/app/routes.dart',
  );
  check(
    'core und shared kennen keine Features',
    where: (path) =>
        path.startsWith('lib/core/') || path.startsWith('lib/shared/'),
    forbidden: (_, import) =>
        import.startsWith('lib/features/') || import.startsWith('lib/app/'),
  );
  test('Screens nehmen Farben nur aus der Palette', () {
    final violations = [
      for (final path in files.where((path) => inLayer(path, 'presentation')))
        if (RegExp(r'Color\(0x|Colors\.(?!transparent)')
            .hasMatch(File(path).readAsStringSync()))
          path,
    ];
    expect(violations, isEmpty);
  });
}
