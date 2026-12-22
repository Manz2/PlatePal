import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app_shell.dart';
import 'package:platepal/shared/widgets/buttons.dart';
import 'package:platepal/shared/widgets/pill_field.dart';

/// Bedient die App wie eine Person: warten, hinscrollen, tippen, schreiben.
///
/// Ohne `pumpAndSettle`: Das endet nicht, solange sich ein Ladering dreht oder
/// die Linie für „Rückgängig“ läuft. Scheitert ein Schritt, nennt der Fehler
/// den Schritt und alle Texte, die gerade zu sehen sind.
class Robot {
  Robot(this.tester);

  final WidgetTester tester;

  static const _frame = Duration(milliseconds: 100);

  /// Steht in jeder Fehlermeldung.
  String step = 'Start';

  Future<void> pause([int milliseconds = 600]) async {
    for (var past = 0; past < milliseconds; past += 100) {
      await tester.pump(_frame);
    }
  }

  /// Wartet, bis [condition] gilt.
  Future<void> until(
    bool Function() condition, {
    required String what,
    int seconds = 30,
  }) async {
    for (var i = 0; i < seconds * 10; i++) {
      if (condition()) return;
      await tester.pump(_frame);
    }
    _fail('$what (nach $seconds s)');
  }

  Future<void> see(Finder finder, {int seconds = 30}) => until(
    () => _exists(finder),
    what: 'Nicht erschienen: ${_describe(finder)}',
    seconds: seconds,
  );

  Future<void> seeText(String text) => see(find.text(text));

  Future<void> gone(Finder finder, {int seconds = 30}) => until(
    () => !_exists(finder),
    what: 'Nicht verschwunden: ${_describe(finder)}',
    seconds: seconds,
  );

  /// Holt [finder] in die Mitte des Bilds, auch aus einer langen Liste, deren
  /// Zeilen erst beim Scrollen entstehen.
  Future<void> reveal(Finder finder) async {
    for (var i = 0; i < 20 && !_exists(finder); i++) {
      await tester.pump(_frame);
    }
    for (var i = 0; i < 5 && !_exists(finder); i++) {
      await _scrollTo(finder);
      await pause();
    }
    if (!_exists(finder)) _fail('Nicht gefunden: ${_describe(finder)}');
    await Scrollable.ensureVisible(finder.evaluate().first, alignment: 0.5);
    await pause(200);
  }

  Future<void> tap(Finder finder) async {
    // Seitenübergänge und Blätter ausfahren lassen, sonst trifft es daneben.
    await see(finder, seconds: 2).onError<TestFailure>((_, _) {});
    await pause(500);
    await reveal(finder);
    final target = finder.hitTestable();
    await until(
      () => _exists(target),
      what: 'Verdeckt oder außerhalb des Bilds: ${_describe(finder)}',
      seconds: 10,
    );
    await tester.tap(target.first);
    await pause(200);
  }

  /// Tippt, sobald [finder] frei liegt. Für Knöpfe, die gleich verschwinden.
  Future<void> tapQuickly(Finder finder) async {
    final target = finder.hitTestable();
    await see(target);
    await tester.tap(target.first);
    await pause(200);
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> tapButton(String label) => tap(pillButton(label));

  Future<void> tapIcon(String label) => tap(iconButton(label));

  Future<void> openTab(String label) => tap(
    find.descendant(of: find.byType(AppNavBar), matching: find.text(label)),
  );

  /// Schreibt in das Textfeld unter [finder] und schließt die Tastatur, denn
  /// solange sie offen ist, fehlen die Knöpfe am unteren Rand.
  Future<void> enter(Finder finder, String text) async {
    final field = find.descendant(
      of: finder,
      matching: find.byType(EditableText),
      matchRoot: true,
    );
    await reveal(field);
    String current() =>
        tester.widget<EditableText>(field.first).controller.text;
    // Eine echte Tastatur kann beim Öffnen noch den alten Stand melden.
    for (var attempt = 0; attempt < 3 && current() != text; attempt++) {
      // Sonst öffnet flutter_test für dasselbe Feld keine Tastatur mehr.
      tester.binding.focusedEditable = null;
      await tester.enterText(field.first, text);
      await pause(200);
      await closeKeyboard();
    }
    if (current() != text) {
      _fail('Feld ${_describe(finder)} enthält „${current()}“ statt „$text“');
    }
  }

  Future<void> closeKeyboard() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await pause(200);
    await until(
      () => tester.view.viewInsets.bottom == 0,
      what: 'Tastatur bleibt offen',
      seconds: 10,
    );
  }

  Finder pillButton(String label) => find.byWidgetPredicate(
    (widget) => widget is PillButton && widget.label == label,
    description: 'Knopf „$label“',
  );

  Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is RoundIconButton && widget.label == label,
    description: 'Icon-Knopf „$label“',
  );

  Finder pillField(String label) => find.byWidgetPredicate(
    (widget) => widget is PillField && widget.label == label,
    description: 'Feld „$label“',
  );

  static bool _exists(Finder finder) => finder.evaluate().isNotEmpty;

  static String _describe(Finder finder) =>
      finder.describeMatch(Plurality.many);

  /// Blättert die größte sichtbare Liste durch, erst nach unten, dann von oben.
  Future<void> _scrollTo(Finder finder) async {
    final position = _page();
    if (position == null) return;
    for (final fromTop in const [false, true]) {
      if (fromTop) position.jumpTo(position.minScrollExtent);
      while (true) {
        await tester.pump(_frame);
        if (_exists(finder) || !position.hasContentDimensions) return;
        if (position.pixels >= position.maxScrollExtent) break;
        position.jumpTo(
          (position.pixels + position.viewportDimension * 0.6).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
      }
    }
  }

  ScrollPosition? _page() {
    ScrollPosition? largest;
    for (final element in find.byType(Scrollable).evaluate()) {
      final state = (element as StatefulElement).state as ScrollableState;
      if (axisDirectionToAxis(state.axisDirection) != Axis.vertical) continue;
      if (element.findAncestorWidgetOfExactType<EditableText>() != null) {
        continue;
      }
      final position = state.position;
      if (!position.hasContentDimensions) continue;
      if (position.maxScrollExtent > (largest?.maxScrollExtent ?? 0)) {
        largest = position;
      }
    }
    return largest;
  }

  Never _fail(String message) => fail(
    'Schritt „$step“: $message\nZu sehen: ${visibleTexts().join(' | ')}',
  );

  /// Texte auf dem Schirm, höchstens 60.
  List<String> visibleTexts() => [
    for (final element in find.byType(RichText).evaluate())
      if ((element.widget as RichText).text.toPlainText().trim() case final text
          when text.isNotEmpty)
        text,
  ].take(60).toList();
}
