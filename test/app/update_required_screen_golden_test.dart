@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/routes.dart';

import '../helpers/app_harness.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Update nötig ${brightness.name}', (tester) async {
      final app = await AppHarness.pump(
        tester,
        location: Routes.updateRequired,
        brightness: brightness,
      );
      await app.screenshot('update_required_${brightness.name}');
    });
  }
}
