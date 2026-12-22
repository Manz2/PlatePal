import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_palette.dart';
import '../../../shared/app_text.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/color_page.dart';
import '../../../shared/widgets/plate.dart';
import '../application/recipe_editor.dart';
import '../application/recipe_providers.dart';
import 'editor/editor_form.dart';
import 'editor/editor_photos.dart';

/// Rezept anlegen, nach dem Import prüfen oder bearbeiten.
class RecipeEditorScreen extends ConsumerWidget {
  const RecipeEditorScreen({this.recipeId, this.initialTitle, super.key});

  /// `null` legt ein neues Rezept an.
  final String? recipeId;

  /// Vorbelegter Name eines neuen Rezepts.
  final String? initialTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final provider = recipeEditorProvider(
      recipeId: recipeId,
      initialTitle: initialTitle,
    );
    return switch (ref.watch(provider)) {
      AsyncData(value: final state?) => EditorForm(
        provider: provider,
        state: state,
      ),
      AsyncData() => _EditorMessage(
        tone: palette.page,
        icon: AppIcons.plate,
        message: l10n.recipeNotFound,
        action: l10n.recipeToList,
        onAction: () => context.go(Routes.recipes),
      ),
      AsyncError() => _EditorMessage(
        tone: palette.mustardPage,
        icon: AppIcons.offline,
        title: l10n.offlineTitle,
        message: l10n.offlineMessage,
        action: l10n.offlineRetry,
        onAction: () => _reload(ref, provider),
      ),
      _ => ColorPage(
        tone: palette.page,
        child: const Center(child: AddingIndicator()),
      ),
    };
  }

  void _reload(WidgetRef ref, RecipeEditorProvider provider) {
    ref
      ..invalidate(recipesProvider)
      ..invalidate(provider);
  }
}

/// Ganze Seite statt des Formulars: Fehler oder Rezept verschwunden.
class _EditorMessage extends StatelessWidget {
  const _EditorMessage({
    required this.tone,
    required this.icon,
    required this.message,
    required this.action,
    required this.onAction,
    this.title,
  });

  final Tone tone;
  final AppIcons icon;
  final String? title;
  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => ColorPage(
    tone: tone,
    child: ScrollableFill(
      top: Padding(
        padding: const EdgeInsets.fromLTRB(24, 17, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title ?? '', style: AppText.title()),
            const SizedBox(height: 36),
            Center(
              child: EmptyPlate(
                size: 290,
                child: AppIcon(icon, size: 76, strokeWidth: 1.6),
              ),
            ),
          ],
        ),
      ),
      bottom: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 22,
          children: [
            Text(message, style: AppText.body),
            PillButton(label: action, onPressed: onAction),
          ],
        ),
      ),
    ),
  );
}
