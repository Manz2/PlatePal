import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:platepal/app/routes.dart';
import 'package:platepal/core/device/alarm_signal.dart';
import 'package:platepal/core/device/screen_wakelock.dart';
import 'package:platepal/core/error/failure.dart';
import 'package:platepal/core/time/clock_provider.dart';
import 'package:platepal/features/recipes/domain/recipe.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/finders.dart';
import '../../../helpers/sample_recipes.dart';
import '../recording_alarm.dart';

void main() {
  late DateTime now;
  late RecordingAlarm alarm;
  late List<bool> wakelock;
  late List<Override> overrides;

  setUp(() {
    now = DateTime(2026, 1, 1, 18);
    alarm = RecordingAlarm();
    // Der vorige Test räumt erst jetzt auf und darf hier nicht mitzählen.
    final calls = wakelock = [];
    overrides = [
      clockProvider.overrideWithValue(Clock(() => now)),
      alarmSignalProvider.overrideWithValue(alarm),
      setScreenWakelockProvider.overrideWithValue(
        ({required enabled}) async => calls.add(enabled),
      ),
    ];
  });

  Future<AppHarness> pump(
    WidgetTester tester, {
    Recipe? recipe,
    String? location,
    double width = 390,
    double height = 844,
    double textScale = 1,
  }) => AppHarness.pump(
    tester,
    location: location ?? Routes.cookRecipe('pizza', servings: 2),
    recipes: [recipe ?? samplePizza],
    overrides: overrides,
    width: width,
    height: height,
    textScale: textScale,
  );

  Future<void> next(WidgetTester tester, [int times = 1]) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('blättert mit Knöpfen und Wischen bis „Fertig“', (tester) async {
    final app = await pump(tester);
    expect(find.text('Schritt 1 von 5'), findsOneWidget);
    expect(find.text(samplePizza.steps.first), findsOneWidget);

    await next(tester);
    expect(find.text('Schritt 2 von 5'), findsOneWidget);
    await tester.fling(
      find.text(samplePizza.steps[1]),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Schritt 3 von 5'), findsOneWidget);
    await tester.tap(findIconButton('Schritt zurück'));
    await tester.pumpAndSettle();
    expect(find.text('Schritt 2 von 5'), findsOneWidget);

    await next(tester, 3);
    expect(find.text('Weiter'), findsNothing);
    await tester.tap(find.text('Fertig'));
    await tester.pumpAndSettle();
    expect(app.location, Routes.recipe('pizza'));
  });

  testWidgets('zeigt nur die Zutaten des Schritts, umgerechnet', (
    tester,
  ) async {
    await pump(tester, location: Routes.cookRecipe('pizza', servings: 4));
    expect(find.text('Für 4 Portionen'), findsNothing);
    await next(tester);
    expect(find.text('Für 4 Portionen'), findsOneWidget);
    expect(find.text('300 g Passierte Tomaten'), findsOneWidget);
    expect(find.text('4 EL Olivenöl'), findsOneWidget);
    expect(find.text('etwas Salz'), findsOneWidget);
    expect(find.textContaining('Mozzarella'), findsNothing);
  });

  testWidgets('„Alle Zutaten“ zeigt alle, Haken gelten auch im Rezept', (
    tester,
  ) async {
    final app = await pump(tester, location: Routes.recipe('pizza'));
    app.router.push(Routes.cookRecipe('pizza', servings: 4)).ignore();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alle Zutaten'));
    await tester.pumpAndSettle();
    expect(find.text('300 g'), findsOneWidget);
    await tester.tap(find.text('Blattspinat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schließen'));
    await tester.pumpAndSettle();
    await tester.tap(findIconButton('Kochen beenden'));
    await tester.pumpAndSettle();

    expect(app.location, Routes.recipe('pizza'));
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('Blattspinat')),
      isSemantics(isChecked: true),
    );
    expect(
      tester.getSemantics(find.text('Ricotta')),
      isSemantics(isChecked: false),
    );
    semantics.dispose();
  });

  testWidgets('Timer aus dem Schritt läuft beim Blättern weiter', (
    tester,
  ) async {
    await pump(tester);
    await next(tester, 3);
    await tester.tap(find.text('10 Minuten starten'));
    await tester.pump();
    expect(find.text('10:00'), findsOneWidget);

    await next(tester);
    expect(find.text('10:00'), findsOneWidget);
    now = now.add(const Duration(seconds: 55));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('9:05'), findsOneWidget);

    now = now.add(const Duration(minutes: 20));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Zeit ist um'), findsOneWidget);
    expect(alarm.ringing, isTrue);
    await tester.tap(findIconButton('Timer stoppen'));
    await tester.pump();
    expect(alarm.ringing, isFalse);
    expect(find.text('Zeit ist um'), findsNothing);
  });

  testWidgets('ohne Dauer im Schritt lässt sich ein Timer stellen', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Timer stellen'));
    await tester.pumpAndSettle();
    expect(find.text('5 Minuten'), findsOneWidget);
    await tester.tap(findIconButton('Eine Minute mehr'));
    await tester.tap(findIconButton('Eine Minute mehr'));
    await tester.tap(findIconButton('Eine Minute weniger'));
    await tester.pump();
    expect(find.text('6 Minuten'), findsOneWidget);
    await tester.tap(find.text('Los'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('6:00'), findsOneWidget);
  });

  testWidgets('hält den Bildschirm nur beim Kochen an', (tester) async {
    await pump(tester);
    expect(wakelock, [true]);
    await tester.tap(findIconButton('Kochen beenden'));
    await tester.pumpAndSettle();
    expect(wakelock, [true, false]);
  });

  testWidgets('läuft ohne Plugin für den Bildschirm', (tester) async {
    await AppHarness.pump(
      tester,
      location: Routes.cookRecipe('pizza'),
      recipes: [samplePizza],
    );
    expect(find.text('Schritt 1 von 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rezept ohne Schritte', (tester) async {
    await pump(tester, recipe: samplePizza.copyWith(steps: []));
    expect(find.text('Dieses Rezept hat noch keine Schritte.'), findsOneWidget);
    expect(find.text('Bearbeiten'), findsOneWidget);
  });

  testWidgets('nicht gefunden und Fehler', (tester) async {
    final app = await pump(tester, location: Routes.cookRecipe('weg'));
    expect(find.text('Dieses Rezept gibt es nicht mehr.'), findsOneWidget);
    app.recipes.recipes.addError(const Failure.network());
    await tester.pumpAndSettle();
    expect(find.textContaining('Kein Netz'), findsOneWidget);
  });

  testWidgets('weniger Schritte nach einer Änderung auf einem anderen Gerät', (
    tester,
  ) async {
    final app = await pump(tester);
    await next(tester, 4);
    await app.recipes.update(
      before: samplePizza,
      after: samplePizza.copyWith(steps: samplePizza.steps.sublist(0, 2)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Schritt 2 von 2'), findsOneWidget);
    expect(find.text('Fertig'), findsOneWidget);
  });

  for (final (width, height, textScale) in const [
    (360.0, 640.0, 1.0),
    (360.0, 640.0, 1.3),
    (390.0, 844.0, 1.3),
  ]) {
    testWidgets('passt auf $width × $height bei Schrift $textScale', (
      tester,
    ) async {
      final long = 'Alles sehr sorgfältig unterheben und dabei ruhen. ' * 12;
      await pump(
        tester,
        recipe: samplePizza.copyWith(steps: [...samplePizza.steps, long]),
        width: width,
        height: height,
        textScale: textScale,
      );
      await next(tester, 3);
      await tester.tap(find.text('10 Minuten starten'));
      await tester.pump();
      now = now.add(const Duration(hours: 1));
      await tester.pump(const Duration(seconds: 1));
      await next(tester, 2);
      // Lange Schritte scrollen bis zum Ende.
      await tester.scrollUntilVisible(
        find.text('Alle Zutaten'),
        200,
        scrollable: find
            .ancestor(
              of: find.textContaining('unterheben'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Alle Zutaten').hitTestable(), findsOneWidget);
    });
  }
}
