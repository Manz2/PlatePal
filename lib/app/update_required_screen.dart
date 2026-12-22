import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/error/app_logger.dart';
import '../l10n/app_localizations.dart';
import '../shared/app_palette.dart';
import '../shared/app_text.dart';
import '../shared/widgets/app_icon.dart';
import '../shared/widgets/buttons.dart';
import '../shared/widgets/color_page.dart';
import '../shared/widgets/plate.dart';

/// Adressen des Stores, die erste zuerst. Die zweite öffnet der Browser, falls
/// die Store-App fehlt. Die App-ID im App Store steht noch nicht fest; bis
/// dahin führt iOS zur Suche nach „PlatePal“.
List<Uri> storeUris(TargetPlatform platform) => [
  for (final uri
      in platform == TargetPlatform.iOS
          ? const [
              'itms-apps://itunes.apple.com/WebObjects/MZStore.woa/wa/search'
                  '?media=software&term=PlatePal',
              'https://apps.apple.com/search?term=PlatePal',
            ]
          : const [
              'market://details?id=com.platepal.android',
              'https://play.google.com/store/apps/details?id=com.platepal.android',
            ])
    Uri.parse(uri),
];

/// Sperrt eine zu alte Version. Zurück geht es nur über ein Update.
class UpdateRequiredScreen extends ConsumerWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ColorPage(
      tone: AppPalette.of(context).mustardPage,
      child: ScrollableFill(
        bottomInset: 16,
        top: const Padding(
          padding: EdgeInsets.fromLTRB(24, 37, 24, 32),
          child: Center(
            child: EmptyPlate(
              size: 340,
              child: AppIcon(AppIcons.plate, size: 96, strokeWidth: 1.5),
            ),
          ),
        ),
        bottom: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(l10n.updateTitle, style: AppText.title()),
              ),
              const SizedBox(height: 14),
              Text(l10n.updateMessage, style: AppText.body),
              const SizedBox(height: 24),
              PillButton(
                label: l10n.updateAction,
                onPressed: () =>
                    unawaited(_openStore(ref.read(appLoggerProvider))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openStore(AppLogger logger) async {
    for (final uri in storeUris(defaultTargetPlatform)) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
        logger.warning('Store nicht geöffnet');
      } on PlatformException catch (error, stack) {
        logger.warning('Store nicht geöffnet', error, stack);
      }
    }
  }
}
