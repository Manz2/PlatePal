import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/images/image_compressor.dart';
import '../../../core/images/remote_images.dart';
import '../../auth/application/auth_providers.dart';
import '../data/firebase_recipe_import_repository.dart';
import '../domain/imported_recipe.dart';
import '../domain/recipe_import_repository.dart';

part 'recipe_import_providers.g.dart';

/// `null` ohne angemeldetes Konto.
@Riverpod(keepAlive: true)
RecipeImportRepository? recipeImportRepository(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return FirebaseRecipeImportRepository(
    uid: uid,
    functions: ref.watch(firebaseFunctionsProvider),
    compressor: ref.watch(imageCompressorProvider),
    remote: ref.watch(remoteImagesProvider),
    logger: ref.watch(appLoggerProvider),
    temporaryDirectory: getTemporaryDirectory,
  );
}

/// Ergebnis des letzten Imports, das der Editor übernimmt.
@Riverpod(keepAlive: true)
class ImportResult extends _$ImportResult {
  @override
  ImportedRecipe? build() {
    // Ein anderes Konto erbt kein Ergebnis.
    ref.watch(currentUidProvider);
    return null;
  }

  void set(ImportedRecipe result) => state = result;

  void clear() => state = null;
}
