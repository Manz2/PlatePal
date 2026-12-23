/// Pfade der App. Routen tragen nur IDs/Parameter, keine Objekte.
abstract final class Routes {
  static const splash = '/splash';
  static const updateRequired = '/update-required';

  static const login = '/login';
  static const register = '/register';
  static const passwordReset = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const name = '/name';

  static const today = '/';
  static const recipes = '/recipes';
  static const newRecipe = '/new';
  static const favorites = '/favorites';
  static const profile = '/profile';

  static const importPhoto = '/import/photo';
  static const importPhotoFromGallery = '$importPhoto?source=gallery';
  static const importLink = '/import/link';

  /// Editor für ein neues Rezept; übernimmt ein Import-Ergebnis, falls da.
  static const createRecipe = '/create';

  static const recipePattern = '/recipe/:id';
  static const editRecipePattern = '/recipe/:id/edit';
  static const cookRecipePattern = '/recipe/:id/cook';
  static const recipePhotosPattern = '/recipe/:id/photos';

  static String recipe(String id) => '/recipe/$id';
  static String editRecipe(String id) => '/recipe/$id/edit';

  /// Kochmodus; [servings] ist die auf der Detailseite gewählte Portionszahl.
  static String cookRecipe(String id, {int? servings}) => servings == null
      ? '/recipe/$id/cook'
      : '/recipe/$id/cook?servings=$servings';

  /// Fotos eines Rezepts, beginnend beim Bild [start].
  static String recipePhotos(String id, {int start = 0}) =>
      '/recipe/$id/photos?start=$start';

  /// Editor mit vorbelegtem Namen (aus der Suche).
  static String createRecipeNamed(String title) =>
      Uri(path: createRecipe, queryParameters: {'title': title}).toString();
}
