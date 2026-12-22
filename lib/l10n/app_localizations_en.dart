// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PlatePal';

  @override
  String get loading => 'Loading';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get undo => 'Undo';

  @override
  String get errorNetwork => 'No connection. Check your network and try again.';

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get errorPermission => 'This account isn’t allowed to do that.';

  @override
  String get errorSaveFailed => 'Your last change couldn’t be saved.';

  @override
  String get navLabel => 'Main menu';

  @override
  String get navToday => 'Today';

  @override
  String get navRecipes => 'Recipes';

  @override
  String get navNew => 'New';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navProfile => 'Profile';

  @override
  String get authTagline => 'All your recipes in one place.';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authLogin => 'Sign in';

  @override
  String get authForgotPassword => 'Forgot your password?';

  @override
  String get authRegisterPrompt => 'New here? Create an account';

  @override
  String get authRegisterTitle => 'Create an account';

  @override
  String get authRegisterIntro =>
      'Cooking together? One account is enough. Just sign in with the same details on every phone.';

  @override
  String get authPasswordHint => 'At least 6 characters';

  @override
  String get authRegister => 'Create account';

  @override
  String get authEmailRequired => 'Enter your email address.';

  @override
  String get authPasswordRequired => 'Enter your password.';

  @override
  String get authErrorTitle => 'That didn’t work.';

  @override
  String get authErrorCredentials =>
      'Email or password is wrong. Check both and try again.';

  @override
  String get authErrorInvalidEmail => 'That email address isn’t valid.';

  @override
  String get authErrorEmailInUse =>
      'There’s already an account for this email. Sign in with it instead.';

  @override
  String get authErrorWeakPassword =>
      'That password is too short. Use at least 6 characters.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorSession => 'Your session has expired. Sign in again.';

  @override
  String get authErrorGeneric => 'Signing in didn’t work. Please try again.';

  @override
  String get authResetTitle => 'Forgot your password?';

  @override
  String get authResetIntro => 'We’ll send you a link to set a new password.';

  @override
  String get authResetSend => 'Send link';

  @override
  String get authInboxTitle => 'Check your inbox';

  @override
  String get authResetSent =>
      'If there’s an account for this address, the link will arrive shortly. Check your spam folder too.';

  @override
  String get authResend => 'Send again';

  @override
  String get authToLogin => 'Back to sign in';

  @override
  String get authVerifyRequired =>
      'Tap the link in our email. Then you can continue here.';

  @override
  String get authVerifyOptional =>
      'Confirm your email address so you can reset your password later. Tap below and we’ll send you the link.';

  @override
  String get authVerifyDone => 'I’ve confirmed it';

  @override
  String get authVerifyResend => 'Send the email again';

  @override
  String get authVerifySend => 'Send the email';

  @override
  String get authVerifyLater => 'Later';

  @override
  String get authVerifySent => 'The email is on its way.';

  @override
  String get authStillUnverified =>
      'Your address isn’t confirmed yet. Tap the link in the email first.';

  @override
  String get nameTitle => 'What’s your name?';

  @override
  String get nameIntro =>
      'Your name appears in the profile. Sharing the account? Pick one together.';

  @override
  String get nameLabel => 'Your name';

  @override
  String get nameRequired => 'Enter a name.';

  @override
  String get nameContinue => 'Let’s go';

  @override
  String get nameEditTitle => 'Change name';

  @override
  String get nameSave => 'Save';

  @override
  String get updateTitle => 'Time for an update';

  @override
  String get updateMessage =>
      'This version of PlatePal is too old. Get the new one from the store.';

  @override
  String get updateAction => 'Open the store';

  @override
  String get todayTitle => 'What’s for dinner?';

  @override
  String get todayCook => 'I’ll cook this';

  @override
  String get todayOther => 'Something else';

  @override
  String get todayEmptyPlate => 'Nothing on the plate yet';

  @override
  String get todayEmptyMessage =>
      'Take a photo of your first recipe or grab one from the web.';

  @override
  String get todayEmptyPhoto => 'Photograph a recipe';

  @override
  String get todayEmptyLink => 'Paste a link';

  @override
  String get offlineTitle => 'No signal in the kitchen';

  @override
  String get offlineMessage =>
      'Your recipes couldn’t be loaded. Check your connection and try again.';

  @override
  String get offlineRetry => 'Reload';

  @override
  String get recipesTitle => 'All recipes';

  @override
  String get recipesSearchHint => 'Dish or ingredient';

  @override
  String get recipesSearchLabel => 'Search recipes';

  @override
  String get recipesFilter => 'Filter';

  @override
  String recipesFilterActive(int count) {
    return 'Filter, $count active';
  }

  @override
  String get recipesFilterTitle => 'What are you after?';

  @override
  String get recipesFilterClose => 'Close filter';

  @override
  String get recipesSort => 'Sort';

  @override
  String get recipesSortNewest => 'Newest first';

  @override
  String get recipesSortTitle => 'A to Z';

  @override
  String get recipesFilterApply => 'Show recipes';

  @override
  String get recipesNothingFound => 'Nothing found';

  @override
  String recipesNoMatch(String query) {
    return 'You don’t have “$query” yet.';
  }

  @override
  String get recipesNoFilterMatch => 'No recipe matches this filter.';

  @override
  String recipesCreateQuery(String query) {
    return 'Create $query';
  }

  @override
  String get recipesClearSearch => 'Clear search';

  @override
  String get recipesClearFilter => 'Clear filter';

  @override
  String get recipesEmpty => 'Your recipes will show up here.';

  @override
  String get recipesEmptyAction => 'Add your first recipe';

  @override
  String recipesDeleted(String title) {
    return '$title was deleted.';
  }

  @override
  String get dietVegan => 'Vegan';

  @override
  String get dietVegetarian => 'Vegetarian';

  @override
  String get dietGlutenFree => 'Gluten-free';

  @override
  String get pendingWaiting => 'Waiting for network';

  @override
  String get pendingTitle => 'Not synced yet';

  @override
  String get pendingMessage =>
      'Everything is saved on your phone. It syncs by itself as soon as you’re online.';

  @override
  String get pendingRecipe => 'Recipe changed';

  @override
  String get pendingPhotos => 'Photos still to upload';

  @override
  String get pendingOk => 'Got it';

  @override
  String get recipeSavedPending => 'Saved, waiting for network';

  @override
  String get recipeAddFavorite => 'Add to favorites';

  @override
  String get recipeRemoveFavorite => 'Remove from favorites';

  @override
  String get recipeMenu => 'Edit or delete';

  @override
  String get recipeEdit => 'Edit';

  @override
  String get recipeDelete => 'Delete';

  @override
  String recipeDeleteTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get recipeDeleteMessage =>
      'It disappears from every device using this account.';

  @override
  String get recipeDeleteConfirm => 'Delete recipe';

  @override
  String get recipeKeep => 'Keep';

  @override
  String get recipeIngredients => 'Ingredients';

  @override
  String get recipeSteps => 'Method';

  @override
  String get recipePhotos => 'Photos and notes';

  @override
  String get recipeOpenSource => 'Open website';

  @override
  String get recipeCookNow => 'Start cooking';

  @override
  String get recipeNotFound => 'This recipe no longer exists.';

  @override
  String get recipeToList => 'Go to all recipes';

  @override
  String recipePhotoLabel(int index) {
    return 'View photo $index';
  }

  @override
  String get portionsLess => 'One serving less';

  @override
  String get portionsMore => 'One serving more';

  @override
  String photoPosition(int index, int total) {
    return 'Photo $index of $total';
  }

  @override
  String get cookClose => 'Stop cooking';

  @override
  String cookStep(int index, int total) {
    return 'Step $index of $total';
  }

  @override
  String get cookNext => 'Next';

  @override
  String get cookPrevious => 'Previous step';

  @override
  String get cookDone => 'Done';

  @override
  String get cookAllIngredients => 'All ingredients';

  @override
  String get cookTimerSet => 'Set a timer';

  @override
  String get cookTimerStop => 'Stop timer';

  @override
  String get cookTimerDone => 'Time’s up';

  @override
  String get cookTimerStart => 'Start';

  @override
  String get cookTimerLess => 'One minute less';

  @override
  String get cookTimerMore => 'One minute more';

  @override
  String get newTitle => 'New recipe';

  @override
  String get newPhoto => 'Photograph a recipe';

  @override
  String get newPhotoHint =>
      'Cookbook, note or screenshot. The AI types it up for you.';

  @override
  String get newGallery => 'Picture from gallery';

  @override
  String get newLink => 'Paste a link';

  @override
  String get newWrite => 'Write it yourself';

  @override
  String get importPhotoTitle => 'Typing up your recipe';

  @override
  String get importPhotoMessage =>
      'This takes about 30 seconds. You can change everything afterwards.';

  @override
  String get importLinkTitle => 'Recipe from the web';

  @override
  String get importLinkIntro =>
      'Copy the address of the recipe page and paste it here.';

  @override
  String get importLinkLabel => 'Link to the recipe';

  @override
  String get importLinkInvalid =>
      'That isn’t a valid link. It starts with https://.';

  @override
  String get importLinkAction => 'Get recipe';

  @override
  String get importLinkRunning => 'Getting your recipe';

  @override
  String get importLinkRunningMessage =>
      'You can check and change everything afterwards.';

  @override
  String get importPhotoFailedTitle => 'We couldn’t read that';

  @override
  String get importPhotoFailedMessage =>
      'Lay the note flat, turn on a light and shoot from above. That usually works.';

  @override
  String get importPhotoAgain => 'Take a new photo';

  @override
  String get importLinkFailedTitle => 'No recipe here';

  @override
  String get importLinkFailedMessage =>
      'We couldn’t find a recipe on this page. Check the link or take a screenshot, the AI can read that too.';

  @override
  String get importLinkUnreachableTitle => 'The page won’t open';

  @override
  String get importLinkUnreachableMessage =>
      'Check the link or take a screenshot, the AI can read that too.';

  @override
  String get importLinkChange => 'Change link';

  @override
  String get importLinkScreenshot => 'Pick a screenshot';

  @override
  String get importQuotaTitle => 'That’s it for today';

  @override
  String get importQuotaMessage =>
      'The AI has read enough recipes for today. It’s back tomorrow, and you can always write one yourself.';

  @override
  String get importUnavailableTitle => 'The AI is taking a break';

  @override
  String get importUnavailableMessage =>
      'Try again in a few minutes or write the recipe yourself.';

  @override
  String get importOfflineTitle => 'You need a connection for this';

  @override
  String get editorNewTitle => 'New recipe';

  @override
  String get editorEditTitle => 'Edit recipe';

  @override
  String get editorReviewTitle => 'Check the recipe';

  @override
  String get editorReviewNotice =>
      'Highlighted parts were hard to read. Take a quick look.';

  @override
  String get editorUncertain => 'Please check';

  @override
  String get editorAddCover => 'Add photo';

  @override
  String get editorChangeCover => 'Change photo';

  @override
  String get editorRemoveCover => 'Remove photo';

  @override
  String get editorTakePhoto => 'Take a photo';

  @override
  String get editorPickPhoto => 'From gallery';

  @override
  String get editorName => 'Name';

  @override
  String get editorNameHint => 'For example lasagna';

  @override
  String get editorDescription => 'Short description';

  @override
  String get editorServings => 'Serves';

  @override
  String get editorServingsUnknown => 'Not set';

  @override
  String get editorMinutes => 'Time in minutes';

  @override
  String get editorIngredients => 'Ingredients';

  @override
  String get editorIngredient => 'Ingredient';

  @override
  String editorIngredientName(int index) {
    return 'Ingredient $index';
  }

  @override
  String get editorAmount => 'Amount';

  @override
  String editorRemoveIngredient(int index) {
    return 'Remove ingredient $index';
  }

  @override
  String get editorSteps => 'Method';

  @override
  String get editorStep => 'Step';

  @override
  String editorStepName(int index) {
    return 'Step $index';
  }

  @override
  String editorRemoveStep(int index) {
    return 'Remove step $index';
  }

  @override
  String get editorMove => 'Move';

  @override
  String get editorDiets => 'Good for';

  @override
  String get editorLink => 'Link (optional)';

  @override
  String get editorPhotos => 'Photos and notes';

  @override
  String get editorPhotosHint => 'Up to 8 pictures';

  @override
  String get editorAddPhoto => 'Add picture';

  @override
  String editorRemovePhoto(int index) {
    return 'Remove picture $index';
  }

  @override
  String get editorSave => 'Save';

  @override
  String get editorErrorName => 'Give the recipe a name.';

  @override
  String get editorErrorIngredients => 'Add at least one ingredient.';

  @override
  String get editorErrorSteps => 'Describe at least one step.';

  @override
  String get editorErrorLink => 'The link has to start with https://.';

  @override
  String get editorPhotoFailed => 'The picture couldn’t be added.';

  @override
  String get editorDiscard => 'Discard';

  @override
  String get editorDiscardTitle => 'Discard changes?';

  @override
  String get editorDiscardMessage => 'What you just entered will be lost.';

  @override
  String get editorContinue => 'Keep editing';

  @override
  String get favoritesTitle => 'Your favorite plates';

  @override
  String get favoritesEmpty =>
      'Tap the heart on a recipe and it shows up here.';

  @override
  String get favoritesEmptyAction => 'Browse recipes';

  @override
  String get profileChangePhoto => 'Change profile picture';

  @override
  String get profileRemovePhoto => 'Remove profile picture';

  @override
  String get profileChangeName => 'Change name';

  @override
  String get profileFontSize => 'Text size';

  @override
  String get profileFontSample => 'This is how big your recipes look.';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get profileLight => 'Light';

  @override
  String get profileDark => 'Dark';

  @override
  String get profileSystem => 'Match phone';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLanguageSystem => 'Match phone';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileShareHint =>
      'Got another phone? Sign in there with the same account and you’ll have the same recipes everywhere.';

  @override
  String profileVersion(String version) {
    return 'Version $version';
  }

  @override
  String get profileLicenses => 'Licenses';

  @override
  String get signOutUnsyncedTitle => 'Sign out anyway?';

  @override
  String get signOutUnsyncedMessage =>
      'Some changes haven’t synced yet. If you sign out now, they’ll be lost.';

  @override
  String get signOutConfirm => 'Sign out anyway';

  @override
  String get signOutStay => 'Stay signed in';

  @override
  String get deleteAccountTitle => 'Really delete the account?';

  @override
  String get deleteAccountMessage =>
      'This affects everyone using this account and can’t be undone.';

  @override
  String get deleteAccountPassword => 'Your password to confirm';

  @override
  String portions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$_temp0';
  }

  @override
  String pendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting for network',
      one: '1 change waiting for network',
    );
    return '$_temp0';
  }

  @override
  String editorMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count details are missing.',
      one: 'One detail is missing.',
    );
    return '$_temp0';
  }

  @override
  String cookFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'For $count servings',
      one: 'For 1 serving',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get authVerifyOptionalTitle => 'Confirm your email';

  @override
  String get loadFailedTitle => 'That didn’t work';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String cookTimerStartFor(String duration) {
    return 'Start $duration';
  }

  @override
  String cookTimerRemaining(String time) {
    return 'Timer, $time left';
  }

  @override
  String get cookNoSteps => 'This recipe has no steps yet.';

  @override
  String get recipeLinkFailed => 'The page can’t be opened.';

  @override
  String get recipePhotosEmpty => 'There are no pictures here.';

  @override
  String get importFailedTitle => 'That didn’t work';

  @override
  String get importPhotoPreview => 'Your photo';

  @override
  String get photoAccessDenied =>
      'PlatePal can’t use the camera or your photos. Allow it in your phone’s settings.';

  @override
  String get editorErrorIngredientName => 'Add which ingredient this is.';

  @override
  String editorPhotoLabel(int index) {
    return 'Picture $index';
  }

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'English';

  @override
  String get authErrorPassword => 'That password isn’t right. Try again.';
}
