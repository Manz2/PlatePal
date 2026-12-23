import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/photo_failure_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/pill_field.dart';
import '../../../shared/widgets/plate.dart';
import '../../recipes/domain/recipe_link.dart';
import '../application/import_photos.dart';
import '../application/recipe_import.dart';
import '../domain/imported_recipe.dart';
import 'import_views.dart';

/// Rezept von einer Webseite holen: Eingabe, Laufen und Fehler.
class LinkImportScreen extends ConsumerStatefulWidget {
  const LinkImportScreen({super.key});

  @override
  ConsumerState<LinkImportScreen> createState() => _LinkImportScreenState();
}

class _LinkImportScreenState extends ConsumerState<LinkImportScreen> {
  final _import = recipeImportProvider(ImportKind.link);
  final _link = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _submit() {
    // Der Server liest nur https; http-Links gelten fast immer auch so.
    final url = parseWebLink(_link.text)?.replace(scheme: 'https');
    if (url == null) {
      setState(() => _error = AppLocalizations.of(context).importLinkInvalid);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _error = null);
    unawaited(ref.read(_import.notifier).start(ImportSource.link(url)));
  }

  Future<void> _pickScreenshot() async {
    try {
      final picked = await ref
          .read(importPhotosProvider.notifier)
          .fromGallery();
      if (picked && mounted) {
        context.pushReplacement(Routes.importPhoto);
      }
    } on Failure catch (failure) {
      if (!mounted) return;
      ref.read(_import.notifier).cancel();
      setState(
        () => _error = photoFailureText(AppLocalizations.of(context), failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(_import, (_, next) {
      if (next is ImportDone) context.pushReplacement(Routes.createRecipe);
    });
    return switch (ref.watch(_import)) {
      ImportRunning(source: LinkSource(:final url)) ||
      ImportDone(source: LinkSource(:final url)) => ImportRunningPage(
        title: l10n.importLinkRunning,
        message: l10n.importLinkRunningMessage,
        onCancel: () {
          ref.read(_import.notifier).cancel();
          leaveImport(context);
        },
        child: LinkBadge(url: url, iconSize: 84, fontSize: 22),
      ),
      ImportFailed(source: LinkSource(:final url), :final failure) =>
        ImportFailedPage(
          kind: ImportKind.link,
          failure: failure,
          unreadable: EmptyPlate(
            size: 290,
            child: LinkBadge(url: url, iconSize: 76, fontSize: 19),
          ),
          onRetry: () => unawaited(ref.read(_import.notifier).retry()),
          onChange: ref.read(_import.notifier).cancel,
          onScreenshot: () => unawaited(_pickScreenshot()),
          onWrite: () => context.pushReplacement(Routes.createRecipe),
        ),
      _ => _LinkForm(
        controller: _link,
        error: _error,
        onChanged: () {
          if (_error != null) setState(() => _error = null);
        },
        onSubmit: _submit,
      ),
    };
  }
}

class _LinkForm extends StatelessWidget {
  const _LinkForm({
    required this.controller,
    required this.error,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String? error;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Auf kleinen Schirmen und über der Tastatur wäre der Teller im Weg.
    final showPlate =
        MediaQuery.viewInsetsOf(context).bottom == 0 &&
        MediaQuery.sizeOf(context).height >
            700 * MediaQuery.textScalerOf(context).scale(1);
    return ColorPage(
      tone: AppPalette.tomato,
      child: Stack(
        children: [
          if (showPlate)
            Positioned(
              left: 120,
              bottom: -190,
              child: ExcludeSemantics(
                child: Plate(
                  size: 420,
                  child: Image.asset(
                    'assets/images/pizza.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          // Ohne Schlüssel baut Flutter das Formular neu auf, sobald der Teller
          // verschwindet. Dann verliert das Feld den Fokus und die Tastatur geht zu.
          Positioned.fill(
            key: const ValueKey('form'),
            child: ScrollableFill(
              top: Padding(
                padding: const EdgeInsets.fromLTRB(24, 9, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Transform.translate(
                        offset: const Offset(-4, 0),
                        child: RoundIconButton(
                          icon: AppIcons.back,
                          label: l10n.back,
                          background: AppPalette.white,
                          color: AppPalette.ink,
                          onPressed: () => leaveImport(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.importLinkTitle,
                        style: AppText.title(44),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(l10n.importLinkIntro, style: AppText.body),
                    const SizedBox(height: 20),
                    PillField(
                      label: l10n.importLinkLabel,
                      controller: controller,
                      hint: 'https://',
                      error: error,
                      onColor: true,
                      autocorrect: false,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.go,
                      onChanged: (_) => onChanged(),
                      onSubmitted: (_) => onSubmit(),
                    ),
                    const SizedBox(height: 24),
                    PillButton(
                      label: l10n.importLinkAction,
                      style: PillStyle.white,
                      onPressed: onSubmit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
