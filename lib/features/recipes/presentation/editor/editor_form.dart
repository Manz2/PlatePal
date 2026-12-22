import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/app_text.dart';
import '../../../../shared/photo_failure_text.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/color_page.dart';
import '../../../../shared/widgets/count_stepper.dart';
import '../../../../shared/widgets/notice.dart';
import '../../../recipe_import/application/recipe_import_providers.dart';
import '../../application/recipe_editor.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_draft.dart';
import '../delete_recipe_sheet.dart';
import 'draft_field.dart';
import 'editor_header.dart';
import 'editor_photos.dart';
import 'editor_rows.dart';
import 'editor_sheets.dart';

/// Das Formular des Editors. Zutaten und Schritte liegen in eigenen Listen,
/// damit auch lange Rezepte beim Tippen flüssig bleiben.
class EditorForm extends ConsumerStatefulWidget {
  const EditorForm({required this.provider, required this.state, super.key});

  final RecipeEditorProvider provider;
  final RecipeEditorState state;

  @override
  ConsumerState<EditorForm> createState() => _EditorFormState();
}

class _EditorFormState extends ConsumerState<EditorForm> {
  final _scroll = ScrollController();

  /// Zeile, die als Nächstes den Cursor bekommt.
  int? _focusKey;

  RecipeEditor get _editor => ref.read(widget.provider.notifier);

  @override
  void initState() {
    super.initState();
    if (widget.state.isReview) {
      // Übernommen: Der nächste neue Entwurf fängt leer an.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(importResultProvider.notifier).clear();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _addIngredient() {
    final key = widget.state.draft.nextKey;
    _editor.edit((draft) => draft.addIngredient());
    setState(() => _focusKey = key);
  }

  void _addStep() {
    final key = widget.state.draft.nextKey;
    _editor.edit((draft) => draft.addStep());
    setState(() => _focusKey = key);
  }

  void _afterIngredient(int index) {
    final rows = widget.state.draft.ingredients;
    if (index + 1 < rows.length) {
      setState(() => _focusKey = rows[index + 1].key);
    } else {
      _addIngredient();
    }
  }

  void _save() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_editor.save()) {
      if (widget.state.addingTo == null) _scroll.jumpTo(0);
      return;
    }
    final id = widget.state.id;
    if (widget.state.before == null) {
      context.pushReplacement(Routes.recipe(id));
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.recipe(id));
    }
  }

  Future<void> _close() async {
    if (widget.state.hasChanges) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (!await showDiscardSheet(context) || !mounted) return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(
        widget.state.before == null
            ? Routes.newRecipe
            : Routes.recipe(widget.state.id),
      );
    }
  }

  Future<void> _delete(Recipe recipe) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final confirmed = await showDeleteRecipeSheet(context, title: recipe.title);
    if (!confirmed || !mounted) return;
    _editor.delete();
    context.go(Routes.recipes);
  }

  Future<void> _choosePhoto(PhotoSlot slot) async {
    if (widget.state.addingTo != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context);
    final hasCover = widget.state.draft.cover != null;
    final choice = await showPhotoSheet(
      context,
      title: switch (slot) {
        PhotoSlot.attachments => l10n.editorAddPhoto,
        PhotoSlot.cover when hasCover => l10n.editorChangeCover,
        PhotoSlot.cover => l10n.editorAddCover,
      },
      canRemove: slot == PhotoSlot.cover && hasCover,
    );
    if (!mounted) return;
    switch (choice) {
      case PhotoChoice.camera:
        await _editor.takePhoto(slot);
      case PhotoChoice.gallery:
        await _editor.pickPhotos(slot);
      case PhotoChoice.remove:
        _editor.removeCover();
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = AppPalette.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final safe = MediaQuery.viewPaddingOf(context);
    return PopScope(
      canPop: !state.hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: ColorPage(
        tone: palette.page,
        overlayBackground: palette.editorHeader.background,
        child: Stack(
          children: [
            CustomScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: EditorHeader(
                    cover: state.draft.cover,
                    adding: state.addingTo == PhotoSlot.cover,
                    onClose: () => unawaited(_close()),
                    onCover: () => unawaited(_choosePhoto(PhotoSlot.cover)),
                  ),
                ),
                _box(top: 28, child: _intro(context)),
                ..._ingredients(context),
                ..._steps(context),
                _box(top: 28, child: _extras(context)),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: keyboardOpen ? 24 : 110 + safe.bottom,
                  ),
                ),
              ],
            ),
            // Hält die Statusleiste lesbar, wenn das Formular darunter scrollt.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: safe.top,
              child: ColoredBox(color: palette.editorHeader.background),
            ),
            if (!keyboardOpen)
              Positioned(
                left: 20,
                right: 20,
                bottom: math.max(24, safe.bottom + 4),
                child: PillButton(
                  label: AppLocalizations.of(context).editorSave,
                  height: 62,
                  fontSize: 20,
                  busy: state.addingTo != null,
                  onPressed: _save,
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _box({required Widget child, double top = 0}) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, top, 24, 0),
          child: child,
        ),
      );

  /// Titel, Hinweise, Name, Beschreibung, Portionen und Dauer.
  Widget _intro(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final draft = state.draft;
    final issues = state.issues;
    final missing = issues.difference({DraftIssue.link}).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        Semantics(
          header: true,
          child: Text(switch (state) {
            RecipeEditorState(before: Recipe()) => l10n.editorEditTitle,
            RecipeEditorState(isReview: true) => l10n.editorReviewTitle,
            _ => l10n.editorNewTitle,
          }, style: AppText.title(34)),
        ),
        if (state.photoError case (slot: PhotoSlot.cover, :final failure))
          Notice(message: photoFailureText(l10n, failure)),
        if (issues.isNotEmpty)
          Notice(
            message: missing > 0
                ? l10n.editorMissing(missing)
                : l10n.editorErrorLink,
          )
        else if (state.isReview && draft.hasUncertain)
          Notice(message: l10n.editorReviewNotice),
        DraftField(
          label: l10n.editorName,
          hint: l10n.editorNameHint,
          initialValue: draft.title,
          error: issues.contains(DraftIssue.title)
              ? l10n.editorErrorName
              : null,
          maxLength: Recipe.maxTitleLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onChanged: (text) =>
              _editor.edit((draft) => draft.copyWith(title: text)),
        ),
        DraftField(
          label: l10n.editorDescription,
          initialValue: draft.description,
          maxLength: Recipe.maxDescriptionLength,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (text) =>
              _editor.edit((draft) => draft.copyWith(description: text)),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          children: [
            _title(l10n.editorServings),
            CountStepper(
              label: switch (draft.servings) {
                final count? => l10n.portions(count),
                null => l10n.editorServingsUnknown,
              },
              decreaseLabel: l10n.portionsLess,
              increaseLabel: l10n.portionsMore,
              onDecrease: draft.servings == null
                  ? null
                  : () => _editor.changeServings(-1),
              onIncrease: draft.servings == Recipe.maxServings
                  ? null
                  : () => _editor.changeServings(1),
            ),
          ],
        ),
        DraftField(
          label: l10n.editorMinutes,
          initialValue: draft.totalMinutes?.toString() ?? '',
          keyboardType: TextInputType.number,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (text) => _editor.edit((draft) {
            final minutes = int.tryParse(text) ?? 0;
            return draft.copyWith(totalMinutes: minutes == 0 ? null : minutes);
          }),
        ),
      ],
    );
  }

  List<Widget> _ingredients(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = widget.state.draft.ingredients;
    final issues = widget.state.issues;
    final missing = issues.contains(DraftIssue.ingredients);
    return [
      _box(top: 28, child: _title(l10n.editorIngredients)),
      const SliverToBoxAdapter(child: SizedBox(height: 4)),
      SliverReorderableList(
        itemCount: rows.length,
        proxyDecorator: _lifted,
        onReorderItem: _editor.moveIngredient,
        itemBuilder: (context, index) {
          final row = rows[index];
          return IngredientRow(
            key: ValueKey(row.key),
            index: index,
            row: row,
            focus: _focusKey == row.key,
            onFocused: () => _focusKey = null,
            hasError: missing && index == 0,
            error: issues.contains(DraftIssue.ingredientName) && row.lacksName
                ? l10n.editorErrorIngredientName
                : null,
            onChanged: ({name, amount}) =>
                _editor.editIngredient(row.key, name: name, amount: amount),
            onRemove: () => _editor.removeIngredient(row.key),
            onSubmitted: () => _afterIngredient(index),
          );
        },
      ),
      if (missing) _sectionError(l10n.editorErrorIngredients),
      _addButton(
        l10n.editorIngredient,
        rows.length < Recipe.maxIngredients ? _addIngredient : null,
      ),
    ];
  }

  List<Widget> _steps(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = widget.state.draft.steps;
    final missing = widget.state.issues.contains(DraftIssue.steps);
    return [
      _box(top: 28, child: _title(l10n.editorSteps)),
      const SliverToBoxAdapter(child: SizedBox(height: 4)),
      SliverReorderableList(
        itemCount: rows.length,
        proxyDecorator: _lifted,
        onReorderItem: _editor.moveStep,
        itemBuilder: (context, index) {
          final row = rows[index];
          return StepRow(
            key: ValueKey(row.key),
            index: index,
            row: row,
            focus: _focusKey == row.key,
            onFocused: () => _focusKey = null,
            hasError: missing && index == 0,
            onChanged: (text) => _editor.editStep(row.key, text),
            onRemove: () => _editor.removeStep(row.key),
          );
        },
      ),
      if (missing) _sectionError(l10n.editorErrorSteps),
      _addButton(
        l10n.editorStep,
        rows.length < Recipe.maxSteps ? _addStep : null,
      ),
    ];
  }

  /// Ernährungsweisen, Link, Anhänge und Löschen.
  Widget _extras(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final state = widget.state;
    final draft = state.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(l10n.editorDiets),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (diet, label) in [
              (Diet.vegan, l10n.dietVegan),
              (Diet.vegetarian, l10n.dietVegetarian),
              (Diet.glutenFree, l10n.dietGlutenFree),
            ])
              ChoicePill(
                label: label,
                selected: draft.diets.contains(diet),
                selectedTone: AppPalette.spinach,
                onPressed: () => _editor.toggleDiet(diet),
              ),
          ],
        ),
        const SizedBox(height: 22),
        DraftField(
          label: l10n.editorLink,
          hint: 'https://',
          initialValue: draft.sourceUrl,
          error: state.issues.contains(DraftIssue.link)
              ? l10n.editorErrorLink
              : null,
          keyboardType: TextInputType.url,
          autocorrect: false,
          onChanged: (text) =>
              _editor.edit((draft) => draft.copyWith(sourceUrl: text)),
        ),
        const SizedBox(height: 22),
        _title(l10n.editorPhotos),
        const SizedBox(height: 4),
        Text(
          l10n.editorPhotosHint,
          style: AppText.label.copyWith(fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 12),
        if (state.photoError case (slot: PhotoSlot.attachments, :final failure))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Notice(message: photoFailureText(l10n, failure)),
          ),
        EditorPhotos(
          photos: draft.attachments,
          adding: state.addingTo == PhotoSlot.attachments,
          onAdd: () => unawaited(_choosePhoto(PhotoSlot.attachments)),
          onRemove: _editor.removeAttachment,
        ),
        if (state.before case final before?)
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => unawaited(_delete(before)),
                  borderRadius: BorderRadius.circular(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        AppIcon(AppIcons.trash, color: palette.danger),
                        Flexible(
                          child: Text(
                            l10n.recipeDeleteConfirm,
                            style: AppText.button.copyWith(
                              fontSize: 17,
                              color: palette.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  static Widget _title(String text) =>
      Semantics(header: true, child: Text(text, style: AppText.section()));

  Widget _sectionError(String text) => _box(
    top: 6,
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: AppText.label.copyWith(color: AppPalette.of(context).danger),
      ),
    ),
  );

  static Widget _addButton(String label, VoidCallback? onPressed) => _box(
    top: 14,
    child: Align(
      alignment: Alignment.centerLeft,
      child: IntrinsicWidth(
        child: PillButton(
          label: label,
          icon: AppIcons.plus,
          style: PillStyle.outline,
          height: 50,
          fontSize: 17,
          onPressed: onPressed,
        ),
      ),
    ),
  );

  /// Die Zeile, die gerade verschoben wird.
  static Widget _lifted(Widget child, int index, Animation<double> animation) =>
      Builder(
        builder: (context) => Material(
          color: AppPalette.of(context).page.background,
          elevation: 6,
          borderRadius: BorderRadius.circular(20),
          child: child,
        ),
      );
}
