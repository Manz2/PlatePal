import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/error/failure.dart';
import '../../l10n/app_localizations.dart';
import '../app_palette.dart';
import '../app_text.dart';
import 'app_icon.dart';
import 'buttons.dart';
import 'color_page.dart';
import 'plate.dart';
import 'turning_ring.dart';

/// Titel oben auf einem Tab.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 17, 24, 0),
    child: Semantics(header: true, child: Text(title, style: AppText.title())),
  );
}

/// Seite eines Tabs mit Titel, leerem Teller, Text und Knöpfen. Für leere
/// Zustände und Fehler.
class PlatePage extends StatelessWidget {
  const PlatePage({
    required this.tone,
    required this.title,
    required this.plate,
    required this.maxPlateSize,
    required this.message,
    required this.actions,
    super.key,
  });

  final Tone tone;
  final String title;

  /// Inhalt des Tellers.
  final Widget plate;
  final double maxPlateSize;
  final String message;
  final List<Widget> actions;

  /// Höhe der Knöpfe ab dem dritten, mit Abstand.
  double get _extraActions => math.max(0, actions.length - 2) * 72.0;

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: tone,
    child: ScrollableFill(
      bottomInset: ScrollableFill.navBarInset,
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          PageTitle(title),
          Center(
            child: EmptyPlate(
              // Auf kleinen Schirmen weicht der Teller, nicht der Text.
              size: (MediaQuery.sizeOf(context).height - 514 - _extraActions)
                  .clamp(150, maxPlateSize),
              child: plate,
            ),
          ),
        ],
      ),
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(message, style: AppText.body),
            ),
            ...actions,
          ],
        ),
      ),
    ),
  );
}

/// Ganze Seite, wenn die Rezepte nicht geladen werden konnten.
class LoadFailedPage extends StatelessWidget {
  const LoadFailedPage({required this.error, required this.onRetry, super.key});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = error is NetworkFailure;
    return PlatePage(
      tone: AppPalette.of(context).mustardPage,
      title: offline ? l10n.offlineTitle : l10n.loadFailedTitle,
      plate: AppIcon(
        offline ? AppIcons.offline : AppIcons.plate,
        size: 92,
        strokeWidth: 1.7,
      ),
      maxPlateSize: 300,
      message: switch (error) {
        NetworkFailure() => l10n.offlineMessage,
        PermissionFailure() => l10n.errorPermission,
        _ => l10n.errorUnexpected,
      },
      actions: [PillButton(label: l10n.offlineRetry, onPressed: onRetry)],
    );
  }
}

/// Drehender Teller, solange eine Seite lädt.
class LoadingPlate extends StatelessWidget {
  const LoadingPlate({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      liveRegion: true,
      label: AppLocalizations.of(context).loading,
      child: const TurningRing(
        size: 220,
        child: EmptyPlate(
          size: 180,
          child: AppIcon(AppIcons.plate, size: 56, strokeWidth: 1.5),
        ),
      ),
    ),
  );
}
