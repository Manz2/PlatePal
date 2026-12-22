import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/app_palette.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../application/recipe_list_providers.dart';
import 'recipe_filter_sheet.dart';

/// Suchfeld und Filterknopf über der Liste.
class RecipeListHeader extends ConsumerWidget {
  const RecipeListHeader({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(
      recipeListFilterProvider.select((filter) => filter.diets.length),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 10,
        children: [
          Expanded(child: _SearchField(controller: controller)),
          RoundIconButton(
            icon: AppIcons.filter,
            label: active == 0
                ? l10n.recipesFilter
                : l10n.recipesFilterActive(active),
            size: 52,
            background: active == 0 ? palette.field : palette.accent.background,
            color: active == 0
                ? palette.page.foreground
                : palette.accent.foreground,
            onPressed: () {
              FocusScope.of(context).unfocus();
              unawaited(showRecipeFilterSheet(context));
            },
          ),
        ],
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final color = palette.page.foreground;
    final notifier = ref.read(recipeListFilterProvider.notifier);
    final hasText = ref.watch(
      recipeListFilterProvider.select((filter) => filter.query.isNotEmpty),
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(26),
      borderSide: BorderSide.none,
    );
    return Semantics(
      label: l10n.recipesSearchLabel,
      child: TextField(
        controller: controller,
        onChanged: notifier.setQuery,
        textInputAction: TextInputAction.search,
        inputFormatters: [LengthLimitingTextInputFormatter(100)],
        style: TextStyle(fontSize: 17, height: 1.2, color: color),
        decoration: InputDecoration(
          filled: true,
          fillColor: palette.field,
          hintText: l10n.recipesSearchHint,
          hintStyle: TextStyle(color: color.withValues(alpha: 0.65)),
          constraints: const BoxConstraints(minHeight: 52),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 18, right: 10),
            child: AppIcon(AppIcons.search, size: 22, color: color),
          ),
          prefixIconConstraints: const BoxConstraints(),
          suffixIcon: hasText
              ? RoundIconButton(
                  icon: AppIcons.close,
                  label: l10n.recipesClearSearch,
                  background: Colors.transparent,
                  color: color,
                  iconSize: 20,
                  onPressed: () {
                    controller.clear();
                    notifier.setQuery('');
                  },
                )
              : const SizedBox(width: 18),
          suffixIconConstraints: const BoxConstraints(),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }
}
