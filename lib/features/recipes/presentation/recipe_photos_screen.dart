import 'package:material_ui/material_ui.dart';

/// Platzhalter, bis der Screen gebaut ist.
class RecipePhotosScreen extends StatelessWidget {
  const RecipePhotosScreen({
    required this.recipeId,
    this.initialIndex = 0,
    super.key,
  });

  final String recipeId;
  final int initialIndex;

  @override
  Widget build(BuildContext context) => const Placeholder();
}
