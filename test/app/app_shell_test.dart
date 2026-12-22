import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/router.dart';

import '../helpers/app_harness.dart';

void main() {
  testWidgets('die Leiste wechselt zwischen den fünf Tabs', (tester) async {
    final app = await AppHarness.pump(tester, location: Routes.today);

    for (final (label, path) in const [
      ('Rezepte', Routes.recipes),
      ('Neu', Routes.newRecipe),
      ('Favoriten', Routes.favorites),
      ('Profil', Routes.profile),
      ('Heute', Routes.today),
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(app.location, path);
    }
  });
}
