@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal/app/app.dart';
import 'package:platepal/app/app_shell.dart';
import 'package:platepal/core/images/image_store.dart';
import 'package:platepal/core/settings/device_settings.dart';
import 'package:platepal/shared/app_palette.dart';
import 'package:platepal/shared/app_text.dart';
import 'package:platepal/shared/widgets/app_icon.dart';
import 'package:platepal/shared/widgets/buttons.dart';
import 'package:platepal/shared/widgets/color_page.dart';
import 'package:platepal/shared/widgets/count_stepper.dart';
import 'package:platepal/shared/widgets/notice.dart';
import 'package:platepal/shared/widgets/pill_field.dart';
import 'package:platepal/shared/widgets/plate.dart';
import 'package:platepal/shared/widgets/turning_ring.dart';

import '../helpers/fake_prefs.dart';
import '../helpers/fakes.dart';
import '../helpers/sample_recipes.dart';
import '../helpers/test_images.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Bausteine ${brightness.name}', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(780, 3000);
      addTearDown(tester.view.reset);
      tester.platformDispatcher
        ..platformBrightnessTestValue = brightness
        ..localesTestValue = const [Locale('de')]
        ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
          disableAnimations: true,
        );
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await preloadTestImages(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(FakePrefs()),
            imageStoreProvider.overrideWithValue(FakeImageStore()),
          ],
          child: PlatePalApp(
            router: RouterConfig(
              routerDelegate: _StaticDelegate(const _Catalog()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(PlatePalApp),
        matchesGoldenFile('goldens/design_catalog_${brightness.name}.png'),
      );
    });
  }
}

class _StaticDelegate extends RouterDelegate<Object> with ChangeNotifier {
  _StaticDelegate(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Navigator(
    onDidRemovePage: (_) {},
    pages: [MaterialPage<void>(child: child)],
  );

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}

class _Catalog extends StatelessWidget {
  const _Catalog();

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: AppPalette.of(context).page,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Was gibt’s heute?', style: AppText.title()),
          Text('Zutaten', style: AppText.section()),
          const Text('Knusprig, schnell belegt.', style: AppText.body),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final icon in AppIcons.values) AppIcon(icon)],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RecipePlate(cover: sampleImage('pizza'), size: 100),
              const RecipePlate(cover: null, size: 100),
              const TurningRing(
                size: 120,
                child: EmptyPlate(size: 100, child: AppIcon(AppIcons.heart)),
              ),
            ],
          ),
          for (final style in PillStyle.values)
            PillButton(
              label: style.name,
              style: style,
              icon: AppIcons.camera,
              onPressed: () {},
            ),
          PillButton(label: 'Läuft', busy: true, onPressed: () {}),
          Row(
            spacing: 8,
            children: [
              ChoicePill(label: 'Vegan', selected: false, onPressed: () {}),
              ChoicePill(
                label: 'Vegetarisch',
                selected: true,
                onPressed: () {},
              ),
              RoundIconButton(
                icon: AppIcons.heart,
                label: 'Herz',
                filledIcon: true,
                color: AppPalette.tomato.background,
                onPressed: () {},
              ),
            ],
          ),
          CountStepper(
            label: '2 Portionen',
            decreaseLabel: 'weniger',
            increaseLabel: 'mehr',
            onDecrease: () {},
            onIncrease: () {},
          ),
          const PillField(label: 'Name', hint: 'Zum Beispiel Lasagne'),
          const PillField(label: 'Name', error: 'Gib dem Rezept einen Namen.'),
          const Notice(
            title: 'Das hat nicht geklappt.',
            message: 'Prüf beides.',
          ),
          LinkButton(label: 'Passwort vergessen?', onPressed: () {}),
          AppNavBar(index: 0, onSelected: (_) {}),
        ],
      ),
    ),
  );
}
