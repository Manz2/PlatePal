import 'package:material_ui/material_ui.dart';

/// Platzhalter, bis der Screen gebaut ist.
class CookingScreen extends StatelessWidget {
  const CookingScreen({required this.recipeId, this.servings, super.key});

  final String recipeId;
  final int? servings;

  @override
  Widget build(BuildContext context) => const Placeholder();
}
