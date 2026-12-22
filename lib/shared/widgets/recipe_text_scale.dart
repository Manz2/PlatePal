import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/device_settings.dart';

/// Wendet die Schriftgröße aus dem Profil auf Rezepttexte an, zusätzlich zur
/// Einstellung des Handys.
class RecipeTextScale extends ConsumerWidget {
  const RecipeTextScale({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final factor = ref.watch(
      deviceSettingsProvider.select((settings) => settings.recipeTextScale),
    );
    if (factor == 1) return child;
    final scaler = MediaQuery.textScalerOf(context);
    const base = 16.0;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scaler.scale(base) / base * factor),
      ),
      child: child,
    );
  }
}
