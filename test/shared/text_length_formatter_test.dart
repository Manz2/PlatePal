import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/theme.dart';
import 'package:platepal/shared/text_length_formatter.dart';
import 'package:platepal/shared/widgets/pill_field.dart';

/// Ein sichtbares Zeichen aus 11 UTF-16-Einheiten.
const _family = '👨‍👩‍👧‍👦';

void main() {
  TextEditingValue value(String text) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  String format(String before, String after, {int max = 20}) =>
      TextLengthFormatter(max)
          .formatEditUpdate(value(before), value(after))
          .text;

  test('zählt wie die Datenbank und zerteilt kein Emoji', () {
    expect(_family.length, 11);
    expect(format('', _family), _family);
    expect(format(_family, '$_family$_family'), _family);
    expect(format('', '${'a' * 15}$_family'), 'a' * 15);
  });

  test('ein volles Feld nimmt nichts an, lässt sich aber kürzen', () {
    expect(format('a' * 20, '${'a' * 10}b${'a' * 10}'), 'a' * 20);
    expect(format('a' * 30, 'a' * 29), 'a' * 29);
  });

  testWidgets('PillField hält die Grenze auch mit Emojis ein', (tester) async {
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
    await tester.enterText(find.byType(TextField), _family * 10);
    expect(controller.text, _family * 5);
  });
}
