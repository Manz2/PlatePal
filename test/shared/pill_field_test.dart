import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/theme.dart';
import 'package:platepal/shared/widgets/pill_field.dart';

void main() {
  Future<TextEditingController> pump(WidgetTester tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: PillField(label: 'Name', controller: controller, maxLength: 60),
        ),
      ),
    );
    return controller;
  }

  testWidgets('maxLength lässt genau so viele Zeichen zu', (tester) async {
    final controller = await pump(tester);
    await tester.enterText(find.byType(TextField), 'ä' * 61);
    expect(controller.text, 'ä' * 60);
  });

  testWidgets('maxLength zählt Emojis wie der Server und zerteilt keins', (
    tester,
  ) async {
    final controller = await pump(tester);
    await tester.enterText(find.byType(TextField), 'x${'🍲' * 40}');
    expect(controller.text, 'x${'🍲' * 29}');
  });
}
