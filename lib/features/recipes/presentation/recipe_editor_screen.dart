import 'package:material_ui/material_ui.dart';

/// Platzhalter, bis der Screen gebaut ist.
class RecipeEditorScreen extends StatelessWidget {
  const RecipeEditorScreen({this.recipeId, this.initialTitle, super.key});

  /// `null` legt ein neues Rezept an.
  final String? recipeId;

  /// Vorbelegter Name eines neuen Rezepts.
  final String? initialTitle;

  @override
  Widget build(BuildContext context) => const Placeholder();
}
