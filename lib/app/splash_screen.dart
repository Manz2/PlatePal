import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../shared/app_palette.dart';
import '../shared/widgets/app_icon.dart';
import '../shared/widgets/color_page.dart';
import '../shared/widgets/plate.dart';
import '../shared/widgets/turning_ring.dart';

/// Startbild, bis die Anmeldung geklärt ist.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: AppPalette.tomato,
    child: Center(
      child: Semantics(
        label: AppLocalizations.of(context).loading,
        child: const TurningRing(
          size: 212,
          child: EmptyPlate(
            size: 184,
            child: AppIcon(AppIcons.plate, size: 64, strokeWidth: 1.5),
          ),
        ),
      ),
    ),
  );
}
