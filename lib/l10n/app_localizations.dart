import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'PlatePal'**
  String get appTitle;

  /// No description provided for @loading.
  ///
  /// In de, this message translates to:
  /// **'Lädt'**
  String get loading;

  /// No description provided for @back.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get back;

  /// No description provided for @close.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In de, this message translates to:
  /// **'Noch mal versuchen'**
  String get retry;

  /// No description provided for @undo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// No description provided for @errorNetwork.
  ///
  /// In de, this message translates to:
  /// **'Kein Netz. Prüf die Verbindung und versuch es noch mal.'**
  String get errorNetwork;

  /// No description provided for @errorUnexpected.
  ///
  /// In de, this message translates to:
  /// **'Da ist etwas schiefgelaufen. Versuch es noch mal.'**
  String get errorUnexpected;

  /// No description provided for @errorPermission.
  ///
  /// In de, this message translates to:
  /// **'Das ist für dieses Konto nicht erlaubt.'**
  String get errorPermission;

  /// No description provided for @errorSaveFailed.
  ///
  /// In de, this message translates to:
  /// **'Die letzte Änderung konnte nicht gespeichert werden.'**
  String get errorSaveFailed;

  /// No description provided for @navLabel.
  ///
  /// In de, this message translates to:
  /// **'Hauptmenü'**
  String get navLabel;

  /// No description provided for @navToday.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get navToday;

  /// No description provided for @navRecipes.
  ///
  /// In de, this message translates to:
  /// **'Rezepte'**
  String get navRecipes;

  /// No description provided for @navNew.
  ///
  /// In de, this message translates to:
  /// **'Neu'**
  String get navNew;

  /// No description provided for @navFavorites.
  ///
  /// In de, this message translates to:
  /// **'Favoriten'**
  String get navFavorites;

  /// No description provided for @navProfile.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @authTagline.
  ///
  /// In de, this message translates to:
  /// **'Alle Rezepte an einem Ort.'**
  String get authTagline;

  /// No description provided for @authEmail.
  ///
  /// In de, this message translates to:
  /// **'E-Mail'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get authPassword;

  /// No description provided for @authShowPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort anzeigen'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort verbergen'**
  String get authHidePassword;

  /// No description provided for @authLogin.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get authLogin;

  /// No description provided for @authForgotPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen?'**
  String get authForgotPassword;

  /// No description provided for @authRegisterPrompt.
  ///
  /// In de, this message translates to:
  /// **'Neu hier? Konto anlegen'**
  String get authRegisterPrompt;

  /// No description provided for @authRegisterTitle.
  ///
  /// In de, this message translates to:
  /// **'Konto anlegen'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterIntro.
  ///
  /// In de, this message translates to:
  /// **'Kocht ihr zusammen? Dann reicht ein Konto für alle. Meldet euch einfach mit denselben Daten an.'**
  String get authRegisterIntro;

  /// No description provided for @authPasswordHint.
  ///
  /// In de, this message translates to:
  /// **'Mindestens 6 Zeichen'**
  String get authPasswordHint;

  /// No description provided for @authRegister.
  ///
  /// In de, this message translates to:
  /// **'Konto anlegen'**
  String get authRegister;

  /// No description provided for @authEmailRequired.
  ///
  /// In de, this message translates to:
  /// **'Gib deine E-Mail-Adresse ein.'**
  String get authEmailRequired;

  /// No description provided for @authPasswordRequired.
  ///
  /// In de, this message translates to:
  /// **'Gib dein Passwort ein.'**
  String get authPasswordRequired;

  /// No description provided for @authErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt.'**
  String get authErrorTitle;

  /// No description provided for @authErrorCredentials.
  ///
  /// In de, this message translates to:
  /// **'E-Mail oder Passwort stimmen nicht. Prüf beides und versuch es noch mal.'**
  String get authErrorCredentials;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In de, this message translates to:
  /// **'Diese E-Mail-Adresse ist nicht gültig.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In de, this message translates to:
  /// **'Zu dieser E-Mail-Adresse gibt es schon ein Konto. Melde dich damit an.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort ist zu kurz. Nimm mindestens 6 Zeichen.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In de, this message translates to:
  /// **'Zu viele Versuche. Warte ein paar Minuten und versuch es noch mal.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In de, this message translates to:
  /// **'Dieses Konto ist gesperrt.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorSession.
  ///
  /// In de, this message translates to:
  /// **'Deine Anmeldung ist abgelaufen. Melde dich neu an.'**
  String get authErrorSession;

  /// No description provided for @authErrorGeneric.
  ///
  /// In de, this message translates to:
  /// **'Die Anmeldung hat nicht geklappt. Versuch es noch mal.'**
  String get authErrorGeneric;

  /// No description provided for @authResetTitle.
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen?'**
  String get authResetTitle;

  /// No description provided for @authResetIntro.
  ///
  /// In de, this message translates to:
  /// **'Wir schicken dir einen Link, mit dem du ein neues Passwort festlegst.'**
  String get authResetIntro;

  /// No description provided for @authResetSend.
  ///
  /// In de, this message translates to:
  /// **'Link schicken'**
  String get authResetSend;

  /// No description provided for @authInboxTitle.
  ///
  /// In de, this message translates to:
  /// **'Schau in dein Postfach'**
  String get authInboxTitle;

  /// No description provided for @authResetSent.
  ///
  /// In de, this message translates to:
  /// **'Gibt es zu dieser Adresse ein Konto, ist der Link gleich da. Sieh auch im Spam nach.'**
  String get authResetSent;

  /// No description provided for @authResend.
  ///
  /// In de, this message translates to:
  /// **'Noch mal schicken'**
  String get authResend;

  /// No description provided for @authToLogin.
  ///
  /// In de, this message translates to:
  /// **'Zur Anmeldung'**
  String get authToLogin;

  /// No description provided for @authVerifyRequired.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf den Link in der E-Mail von uns. Danach geht es hier weiter.'**
  String get authVerifyRequired;

  /// No description provided for @authVerifyOptional.
  ///
  /// In de, this message translates to:
  /// **'Bestätige deine E-Mail-Adresse, damit du dein Passwort später zurücksetzen kannst. Tipp unten, dann schicken wir dir den Link.'**
  String get authVerifyOptional;

  /// No description provided for @authVerifyDone.
  ///
  /// In de, this message translates to:
  /// **'Ich habe bestätigt'**
  String get authVerifyDone;

  /// No description provided for @authVerifyResend.
  ///
  /// In de, this message translates to:
  /// **'E-Mail noch mal schicken'**
  String get authVerifyResend;

  /// No description provided for @authVerifySend.
  ///
  /// In de, this message translates to:
  /// **'E-Mail schicken'**
  String get authVerifySend;

  /// No description provided for @authVerifyLater.
  ///
  /// In de, this message translates to:
  /// **'Später'**
  String get authVerifyLater;

  /// No description provided for @authVerifySent.
  ///
  /// In de, this message translates to:
  /// **'Die E-Mail ist unterwegs.'**
  String get authVerifySent;

  /// No description provided for @authStillUnverified.
  ///
  /// In de, this message translates to:
  /// **'Deine Adresse ist noch nicht bestätigt. Tipp zuerst auf den Link in der E-Mail.'**
  String get authStillUnverified;

  /// No description provided for @nameTitle.
  ///
  /// In de, this message translates to:
  /// **'Wie heißt du?'**
  String get nameTitle;

  /// No description provided for @nameIntro.
  ///
  /// In de, this message translates to:
  /// **'Der Name steht im Profil. Teilt ihr euch das Konto, nehmt einen gemeinsamen.'**
  String get nameIntro;

  /// No description provided for @nameLabel.
  ///
  /// In de, this message translates to:
  /// **'Dein Name'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In de, this message translates to:
  /// **'Gib einen Namen ein.'**
  String get nameRequired;

  /// No description provided for @nameContinue.
  ///
  /// In de, this message translates to:
  /// **'Los geht’s'**
  String get nameContinue;

  /// No description provided for @nameEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Name ändern'**
  String get nameEditTitle;

  /// No description provided for @nameSave.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get nameSave;

  /// No description provided for @updateTitle.
  ///
  /// In de, this message translates to:
  /// **'Zeit für ein Update'**
  String get updateTitle;

  /// No description provided for @updateMessage.
  ///
  /// In de, this message translates to:
  /// **'Diese Version von PlatePal ist zu alt. Lade die neue aus dem Store.'**
  String get updateMessage;

  /// No description provided for @updateAction.
  ///
  /// In de, this message translates to:
  /// **'Zum Store'**
  String get updateAction;

  /// No description provided for @todayTitle.
  ///
  /// In de, this message translates to:
  /// **'Was gibt’s heute?'**
  String get todayTitle;

  /// No description provided for @todayCook.
  ///
  /// In de, this message translates to:
  /// **'Das koch ich'**
  String get todayCook;

  /// No description provided for @todayOther.
  ///
  /// In de, this message translates to:
  /// **'Was anderes'**
  String get todayOther;

  /// No description provided for @todayEmptyPlate.
  ///
  /// In de, this message translates to:
  /// **'Noch nichts auf dem Teller'**
  String get todayEmptyPlate;

  /// No description provided for @todayEmptyMessage.
  ///
  /// In de, this message translates to:
  /// **'Fotografier dein erstes Rezept oder hol dir eins aus dem Netz.'**
  String get todayEmptyMessage;

  /// No description provided for @todayEmptyPhoto.
  ///
  /// In de, this message translates to:
  /// **'Rezept abfotografieren'**
  String get todayEmptyPhoto;

  /// No description provided for @todayEmptyLink.
  ///
  /// In de, this message translates to:
  /// **'Link einfügen'**
  String get todayEmptyLink;

  /// No description provided for @offlineTitle.
  ///
  /// In de, this message translates to:
  /// **'Kein Netz in der Küche'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In de, this message translates to:
  /// **'Deine Rezepte konnten nicht geladen werden. Prüf die Verbindung und versuch es noch mal.'**
  String get offlineMessage;

  /// No description provided for @offlineRetry.
  ///
  /// In de, this message translates to:
  /// **'Noch mal laden'**
  String get offlineRetry;

  /// No description provided for @recipesTitle.
  ///
  /// In de, this message translates to:
  /// **'Alle Rezepte'**
  String get recipesTitle;

  /// No description provided for @recipesSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Gericht oder Zutat'**
  String get recipesSearchHint;

  /// No description provided for @recipesSearchLabel.
  ///
  /// In de, this message translates to:
  /// **'Rezepte suchen'**
  String get recipesSearchLabel;

  /// No description provided for @recipesFilter.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get recipesFilter;

  /// No description provided for @recipesFilterActive.
  ///
  /// In de, this message translates to:
  /// **'Filter, {count} aktiv'**
  String recipesFilterActive(int count);

  /// No description provided for @recipesFilterTitle.
  ///
  /// In de, this message translates to:
  /// **'Was darf’s sein?'**
  String get recipesFilterTitle;

  /// No description provided for @recipesFilterClose.
  ///
  /// In de, this message translates to:
  /// **'Filter schließen'**
  String get recipesFilterClose;

  /// No description provided for @recipesSort.
  ///
  /// In de, this message translates to:
  /// **'Sortieren'**
  String get recipesSort;

  /// No description provided for @recipesSortNewest.
  ///
  /// In de, this message translates to:
  /// **'Neueste zuerst'**
  String get recipesSortNewest;

  /// No description provided for @recipesSortTitle.
  ///
  /// In de, this message translates to:
  /// **'A bis Z'**
  String get recipesSortTitle;

  /// No description provided for @recipesFilterApply.
  ///
  /// In de, this message translates to:
  /// **'Rezepte zeigen'**
  String get recipesFilterApply;

  /// No description provided for @recipesNothingFound.
  ///
  /// In de, this message translates to:
  /// **'Nichts gefunden'**
  String get recipesNothingFound;

  /// No description provided for @recipesNoMatch.
  ///
  /// In de, this message translates to:
  /// **'„{query}“ hast du noch nicht.'**
  String recipesNoMatch(String query);

  /// No description provided for @recipesNoFilterMatch.
  ///
  /// In de, this message translates to:
  /// **'Zu diesem Filter passt kein Rezept.'**
  String get recipesNoFilterMatch;

  /// No description provided for @recipesCreateQuery.
  ///
  /// In de, this message translates to:
  /// **'{query} anlegen'**
  String recipesCreateQuery(String query);

  /// No description provided for @recipesClearSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche löschen'**
  String get recipesClearSearch;

  /// No description provided for @recipesClearFilter.
  ///
  /// In de, this message translates to:
  /// **'Filter löschen'**
  String get recipesClearFilter;

  /// No description provided for @recipesEmpty.
  ///
  /// In de, this message translates to:
  /// **'Hier stehen bald deine Rezepte.'**
  String get recipesEmpty;

  /// No description provided for @recipesEmptyAction.
  ///
  /// In de, this message translates to:
  /// **'Erstes Rezept anlegen'**
  String get recipesEmptyAction;

  /// No description provided for @recipesDeleted.
  ///
  /// In de, this message translates to:
  /// **'{title} ist gelöscht.'**
  String recipesDeleted(String title);

  /// No description provided for @dietVegan.
  ///
  /// In de, this message translates to:
  /// **'Vegan'**
  String get dietVegan;

  /// No description provided for @dietVegetarian.
  ///
  /// In de, this message translates to:
  /// **'Vegetarisch'**
  String get dietVegetarian;

  /// No description provided for @dietGlutenFree.
  ///
  /// In de, this message translates to:
  /// **'Glutenfrei'**
  String get dietGlutenFree;

  /// No description provided for @pendingWaiting.
  ///
  /// In de, this message translates to:
  /// **'Wartet auf Netz'**
  String get pendingWaiting;

  /// No description provided for @pendingTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht übertragen'**
  String get pendingTitle;

  /// No description provided for @pendingMessage.
  ///
  /// In de, this message translates to:
  /// **'Alles ist auf deinem Handy gespeichert. Sobald du Netz hast, wird es von selbst übertragen.'**
  String get pendingMessage;

  /// No description provided for @pendingRecipe.
  ///
  /// In de, this message translates to:
  /// **'Rezept geändert'**
  String get pendingRecipe;

  /// No description provided for @pendingPhotos.
  ///
  /// In de, this message translates to:
  /// **'Bilder fehlen noch'**
  String get pendingPhotos;

  /// No description provided for @pendingOk.
  ///
  /// In de, this message translates to:
  /// **'Alles klar'**
  String get pendingOk;

  /// No description provided for @recipeSavedPending.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert, wartet auf Netz'**
  String get recipeSavedPending;

  /// No description provided for @recipeAddFavorite.
  ///
  /// In de, this message translates to:
  /// **'Zu Favoriten'**
  String get recipeAddFavorite;

  /// No description provided for @recipeRemoveFavorite.
  ///
  /// In de, this message translates to:
  /// **'Favorit entfernen'**
  String get recipeRemoveFavorite;

  /// No description provided for @recipeMenu.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten oder löschen'**
  String get recipeMenu;

  /// No description provided for @recipeEdit.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get recipeEdit;

  /// No description provided for @recipeDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get recipeDelete;

  /// No description provided for @recipeDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'{title} löschen?'**
  String recipeDeleteTitle(String title);

  /// No description provided for @recipeDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Es verschwindet auf allen Geräten mit diesem Konto.'**
  String get recipeDeleteMessage;

  /// No description provided for @recipeDeleteConfirm.
  ///
  /// In de, this message translates to:
  /// **'Rezept löschen'**
  String get recipeDeleteConfirm;

  /// No description provided for @recipeKeep.
  ///
  /// In de, this message translates to:
  /// **'Behalten'**
  String get recipeKeep;

  /// No description provided for @recipeIngredients.
  ///
  /// In de, this message translates to:
  /// **'Zutaten'**
  String get recipeIngredients;

  /// No description provided for @recipeSteps.
  ///
  /// In de, this message translates to:
  /// **'Zubereitung'**
  String get recipeSteps;

  /// No description provided for @recipePhotos.
  ///
  /// In de, this message translates to:
  /// **'Fotos und Zettel'**
  String get recipePhotos;

  /// No description provided for @recipeOpenSource.
  ///
  /// In de, this message translates to:
  /// **'Zur Webseite'**
  String get recipeOpenSource;

  /// No description provided for @recipeCookNow.
  ///
  /// In de, this message translates to:
  /// **'Jetzt kochen'**
  String get recipeCookNow;

  /// No description provided for @recipeNotFound.
  ///
  /// In de, this message translates to:
  /// **'Dieses Rezept gibt es nicht mehr.'**
  String get recipeNotFound;

  /// No description provided for @recipeToList.
  ///
  /// In de, this message translates to:
  /// **'Zu allen Rezepten'**
  String get recipeToList;

  /// No description provided for @recipePhotoLabel.
  ///
  /// In de, this message translates to:
  /// **'Bild {index} ansehen'**
  String recipePhotoLabel(int index);

  /// No description provided for @portionsLess.
  ///
  /// In de, this message translates to:
  /// **'Eine Portion weniger'**
  String get portionsLess;

  /// No description provided for @portionsMore.
  ///
  /// In de, this message translates to:
  /// **'Eine Portion mehr'**
  String get portionsMore;

  /// No description provided for @photoPosition.
  ///
  /// In de, this message translates to:
  /// **'Bild {index} von {total}'**
  String photoPosition(int index, int total);

  /// No description provided for @cookClose.
  ///
  /// In de, this message translates to:
  /// **'Kochen beenden'**
  String get cookClose;

  /// No description provided for @cookStep.
  ///
  /// In de, this message translates to:
  /// **'Schritt {index} von {total}'**
  String cookStep(int index, int total);

  /// No description provided for @cookNext.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get cookNext;

  /// No description provided for @cookPrevious.
  ///
  /// In de, this message translates to:
  /// **'Schritt zurück'**
  String get cookPrevious;

  /// No description provided for @cookDone.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get cookDone;

  /// No description provided for @cookAllIngredients.
  ///
  /// In de, this message translates to:
  /// **'Alle Zutaten'**
  String get cookAllIngredients;

  /// No description provided for @cookTimerSet.
  ///
  /// In de, this message translates to:
  /// **'Timer stellen'**
  String get cookTimerSet;

  /// No description provided for @cookTimerStop.
  ///
  /// In de, this message translates to:
  /// **'Timer stoppen'**
  String get cookTimerStop;

  /// No description provided for @cookTimerDone.
  ///
  /// In de, this message translates to:
  /// **'Zeit ist um'**
  String get cookTimerDone;

  /// No description provided for @cookTimerStart.
  ///
  /// In de, this message translates to:
  /// **'Los'**
  String get cookTimerStart;

  /// No description provided for @cookTimerLess.
  ///
  /// In de, this message translates to:
  /// **'Eine Minute weniger'**
  String get cookTimerLess;

  /// No description provided for @cookTimerMore.
  ///
  /// In de, this message translates to:
  /// **'Eine Minute mehr'**
  String get cookTimerMore;

  /// No description provided for @newTitle.
  ///
  /// In de, this message translates to:
  /// **'Neues Rezept'**
  String get newTitle;

  /// No description provided for @newPhoto.
  ///
  /// In de, this message translates to:
  /// **'Rezept abfotografieren'**
  String get newPhoto;

  /// No description provided for @newPhotoHint.
  ///
  /// In de, this message translates to:
  /// **'Kochbuch, Zettel oder Screenshot. Die KI tippt es für dich ab.'**
  String get newPhotoHint;

  /// No description provided for @newGallery.
  ///
  /// In de, this message translates to:
  /// **'Bild aus der Galerie'**
  String get newGallery;

  /// No description provided for @newLink.
  ///
  /// In de, this message translates to:
  /// **'Link einfügen'**
  String get newLink;

  /// No description provided for @newWrite.
  ///
  /// In de, this message translates to:
  /// **'Selbst schreiben'**
  String get newWrite;

  /// No description provided for @importPhotoTitle.
  ///
  /// In de, this message translates to:
  /// **'Dein Rezept wird abgetippt'**
  String get importPhotoTitle;

  /// No description provided for @importPhotoMessage.
  ///
  /// In de, this message translates to:
  /// **'Das dauert ungefähr 30 Sekunden. Du kannst danach alles noch ändern.'**
  String get importPhotoMessage;

  /// No description provided for @importLinkTitle.
  ///
  /// In de, this message translates to:
  /// **'Rezept aus dem Netz'**
  String get importLinkTitle;

  /// No description provided for @importLinkIntro.
  ///
  /// In de, this message translates to:
  /// **'Kopier die Adresse der Rezeptseite und füg sie hier ein.'**
  String get importLinkIntro;

  /// No description provided for @importLinkLabel.
  ///
  /// In de, this message translates to:
  /// **'Link zum Rezept'**
  String get importLinkLabel;

  /// No description provided for @importLinkInvalid.
  ///
  /// In de, this message translates to:
  /// **'Das ist kein gültiger Link. Er beginnt mit https://.'**
  String get importLinkInvalid;

  /// No description provided for @importLinkAction.
  ///
  /// In de, this message translates to:
  /// **'Rezept holen'**
  String get importLinkAction;

  /// No description provided for @importLinkRunning.
  ///
  /// In de, this message translates to:
  /// **'Dein Rezept wird geholt'**
  String get importLinkRunning;

  /// No description provided for @importLinkRunningMessage.
  ///
  /// In de, this message translates to:
  /// **'Danach kannst du alles noch prüfen und ändern.'**
  String get importLinkRunningMessage;

  /// No description provided for @importPhotoFailedTitle.
  ///
  /// In de, this message translates to:
  /// **'Das war nicht zu lesen'**
  String get importPhotoFailedTitle;

  /// No description provided for @importPhotoFailedMessage.
  ///
  /// In de, this message translates to:
  /// **'Leg den Zettel flach hin, mach Licht an und fotografier von oben. Dann klappt es meistens.'**
  String get importPhotoFailedMessage;

  /// No description provided for @importPhotoAgain.
  ///
  /// In de, this message translates to:
  /// **'Neues Foto machen'**
  String get importPhotoAgain;

  /// No description provided for @importLinkFailedTitle.
  ///
  /// In de, this message translates to:
  /// **'Hier steht kein Rezept'**
  String get importLinkFailedTitle;

  /// No description provided for @importLinkFailedMessage.
  ///
  /// In de, this message translates to:
  /// **'Auf der Seite war kein Rezept zu finden. Prüf den Link oder mach einen Screenshot, den kann die KI auch lesen.'**
  String get importLinkFailedMessage;

  /// No description provided for @importLinkUnreachableTitle.
  ///
  /// In de, this message translates to:
  /// **'Die Seite öffnet sich nicht'**
  String get importLinkUnreachableTitle;

  /// No description provided for @importLinkUnreachableMessage.
  ///
  /// In de, this message translates to:
  /// **'Prüf den Link oder mach einen Screenshot, den kann die KI auch lesen.'**
  String get importLinkUnreachableMessage;

  /// No description provided for @importLinkChange.
  ///
  /// In de, this message translates to:
  /// **'Link ändern'**
  String get importLinkChange;

  /// No description provided for @importLinkScreenshot.
  ///
  /// In de, this message translates to:
  /// **'Screenshot auswählen'**
  String get importLinkScreenshot;

  /// No description provided for @importQuotaTitle.
  ///
  /// In de, this message translates to:
  /// **'Für heute ist Schluss'**
  String get importQuotaTitle;

  /// No description provided for @importQuotaMessage.
  ///
  /// In de, this message translates to:
  /// **'Heute hat die KI schon genug Rezepte gelesen. Morgen geht es weiter, selbst schreiben geht immer.'**
  String get importQuotaMessage;

  /// No description provided for @importUnavailableTitle.
  ///
  /// In de, this message translates to:
  /// **'Die KI macht gerade Pause'**
  String get importUnavailableTitle;

  /// No description provided for @importUnavailableMessage.
  ///
  /// In de, this message translates to:
  /// **'Versuch es in ein paar Minuten noch mal oder schreib das Rezept selbst.'**
  String get importUnavailableMessage;

  /// No description provided for @importOfflineTitle.
  ///
  /// In de, this message translates to:
  /// **'Dafür brauchst du Netz'**
  String get importOfflineTitle;

  /// No description provided for @editorNewTitle.
  ///
  /// In de, this message translates to:
  /// **'Neues Rezept'**
  String get editorNewTitle;

  /// No description provided for @editorEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Rezept bearbeiten'**
  String get editorEditTitle;

  /// No description provided for @editorReviewTitle.
  ///
  /// In de, this message translates to:
  /// **'Rezept prüfen'**
  String get editorReviewTitle;

  /// No description provided for @editorReviewNotice.
  ///
  /// In de, this message translates to:
  /// **'Markierte Stellen waren schwer zu lesen. Schau sie dir kurz an.'**
  String get editorReviewNotice;

  /// No description provided for @editorUncertain.
  ///
  /// In de, this message translates to:
  /// **'Bitte prüfen'**
  String get editorUncertain;

  /// No description provided for @editorAddCover.
  ///
  /// In de, this message translates to:
  /// **'Foto hinzufügen'**
  String get editorAddCover;

  /// No description provided for @editorChangeCover.
  ///
  /// In de, this message translates to:
  /// **'Foto ändern'**
  String get editorChangeCover;

  /// No description provided for @editorRemoveCover.
  ///
  /// In de, this message translates to:
  /// **'Foto entfernen'**
  String get editorRemoveCover;

  /// No description provided for @editorTakePhoto.
  ///
  /// In de, this message translates to:
  /// **'Foto machen'**
  String get editorTakePhoto;

  /// No description provided for @editorPickPhoto.
  ///
  /// In de, this message translates to:
  /// **'Aus der Galerie'**
  String get editorPickPhoto;

  /// No description provided for @editorName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get editorName;

  /// No description provided for @editorNameHint.
  ///
  /// In de, this message translates to:
  /// **'Zum Beispiel Lasagne'**
  String get editorNameHint;

  /// No description provided for @editorDescription.
  ///
  /// In de, this message translates to:
  /// **'Kurz beschrieben'**
  String get editorDescription;

  /// No description provided for @editorServings.
  ///
  /// In de, this message translates to:
  /// **'Reicht für'**
  String get editorServings;

  /// No description provided for @editorServingsUnknown.
  ///
  /// In de, this message translates to:
  /// **'Keine Angabe'**
  String get editorServingsUnknown;

  /// No description provided for @editorMinutes.
  ///
  /// In de, this message translates to:
  /// **'Dauer in Minuten'**
  String get editorMinutes;

  /// No description provided for @editorIngredients.
  ///
  /// In de, this message translates to:
  /// **'Zutaten'**
  String get editorIngredients;

  /// No description provided for @editorIngredient.
  ///
  /// In de, this message translates to:
  /// **'Zutat'**
  String get editorIngredient;

  /// No description provided for @editorIngredientName.
  ///
  /// In de, this message translates to:
  /// **'Zutat {index}'**
  String editorIngredientName(int index);

  /// No description provided for @editorAmount.
  ///
  /// In de, this message translates to:
  /// **'Menge'**
  String get editorAmount;

  /// No description provided for @editorRemoveIngredient.
  ///
  /// In de, this message translates to:
  /// **'Zutat {index} entfernen'**
  String editorRemoveIngredient(int index);

  /// No description provided for @editorSteps.
  ///
  /// In de, this message translates to:
  /// **'Zubereitung'**
  String get editorSteps;

  /// No description provided for @editorStep.
  ///
  /// In de, this message translates to:
  /// **'Schritt'**
  String get editorStep;

  /// No description provided for @editorStepName.
  ///
  /// In de, this message translates to:
  /// **'Schritt {index}'**
  String editorStepName(int index);

  /// No description provided for @editorRemoveStep.
  ///
  /// In de, this message translates to:
  /// **'Schritt {index} entfernen'**
  String editorRemoveStep(int index);

  /// No description provided for @editorMove.
  ///
  /// In de, this message translates to:
  /// **'Verschieben'**
  String get editorMove;

  /// No description provided for @editorDiets.
  ///
  /// In de, this message translates to:
  /// **'Passt für'**
  String get editorDiets;

  /// No description provided for @editorLink.
  ///
  /// In de, this message translates to:
  /// **'Link (wenn du magst)'**
  String get editorLink;

  /// No description provided for @editorPhotos.
  ///
  /// In de, this message translates to:
  /// **'Fotos und Zettel'**
  String get editorPhotos;

  /// No description provided for @editorPhotosHint.
  ///
  /// In de, this message translates to:
  /// **'Bis zu 8 Bilder'**
  String get editorPhotosHint;

  /// No description provided for @editorAddPhoto.
  ///
  /// In de, this message translates to:
  /// **'Bild hinzufügen'**
  String get editorAddPhoto;

  /// No description provided for @editorRemovePhoto.
  ///
  /// In de, this message translates to:
  /// **'Bild {index} entfernen'**
  String editorRemovePhoto(int index);

  /// No description provided for @editorSave.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get editorSave;

  /// No description provided for @editorErrorName.
  ///
  /// In de, this message translates to:
  /// **'Gib dem Rezept einen Namen.'**
  String get editorErrorName;

  /// No description provided for @editorErrorIngredients.
  ///
  /// In de, this message translates to:
  /// **'Trag mindestens eine Zutat ein.'**
  String get editorErrorIngredients;

  /// No description provided for @editorErrorSteps.
  ///
  /// In de, this message translates to:
  /// **'Beschreib mindestens einen Schritt.'**
  String get editorErrorSteps;

  /// No description provided for @editorErrorLink.
  ///
  /// In de, this message translates to:
  /// **'Der Link muss mit https:// beginnen.'**
  String get editorErrorLink;

  /// No description provided for @editorPhotoFailed.
  ///
  /// In de, this message translates to:
  /// **'Das Bild konnte nicht übernommen werden.'**
  String get editorPhotoFailed;

  /// No description provided for @editorDiscard.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get editorDiscard;

  /// No description provided for @editorDiscardTitle.
  ///
  /// In de, this message translates to:
  /// **'Änderungen verwerfen?'**
  String get editorDiscardTitle;

  /// No description provided for @editorDiscardMessage.
  ///
  /// In de, this message translates to:
  /// **'Was du gerade eingegeben hast, geht verloren.'**
  String get editorDiscardMessage;

  /// No description provided for @editorContinue.
  ///
  /// In de, this message translates to:
  /// **'Weiter bearbeiten'**
  String get editorContinue;

  /// No description provided for @favoritesTitle.
  ///
  /// In de, this message translates to:
  /// **'Deine Lieblingsteller'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmpty.
  ///
  /// In de, this message translates to:
  /// **'Tipp bei einem Rezept auf das Herz, dann steht es hier.'**
  String get favoritesEmpty;

  /// No description provided for @favoritesEmptyAction.
  ///
  /// In de, this message translates to:
  /// **'Rezepte ansehen'**
  String get favoritesEmptyAction;

  /// No description provided for @profileChangePhoto.
  ///
  /// In de, this message translates to:
  /// **'Profilbild ändern'**
  String get profileChangePhoto;

  /// No description provided for @profileRemovePhoto.
  ///
  /// In de, this message translates to:
  /// **'Profilbild entfernen'**
  String get profileRemovePhoto;

  /// No description provided for @profileChangeName.
  ///
  /// In de, this message translates to:
  /// **'Name ändern'**
  String get profileChangeName;

  /// No description provided for @profileFontSize.
  ///
  /// In de, this message translates to:
  /// **'Schriftgröße'**
  String get profileFontSize;

  /// No description provided for @profileFontSample.
  ///
  /// In de, this message translates to:
  /// **'So groß stehen deine Rezepte da.'**
  String get profileFontSample;

  /// No description provided for @profileAppearance.
  ///
  /// In de, this message translates to:
  /// **'Aussehen'**
  String get profileAppearance;

  /// No description provided for @profileLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get profileLight;

  /// No description provided for @profileDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get profileDark;

  /// No description provided for @profileSystem.
  ///
  /// In de, this message translates to:
  /// **'Wie das Handy'**
  String get profileSystem;

  /// No description provided for @profileLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get profileLanguage;

  /// No description provided for @profileLanguageSystem.
  ///
  /// In de, this message translates to:
  /// **'Wie das Handy'**
  String get profileLanguageSystem;

  /// No description provided for @profileSignOut.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get profileSignOut;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In de, this message translates to:
  /// **'Account löschen'**
  String get profileDeleteAccount;

  /// No description provided for @profileShareHint.
  ///
  /// In de, this message translates to:
  /// **'Noch ein Handy dabei? Melde dich dort mit demselben Konto an, dann habt ihr überall die gleichen Rezepte.'**
  String get profileShareHint;

  /// No description provided for @profileVersion.
  ///
  /// In de, this message translates to:
  /// **'Version {version}'**
  String profileVersion(String version);

  /// No description provided for @profileLicenses.
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get profileLicenses;

  /// No description provided for @signOutUnsyncedTitle.
  ///
  /// In de, this message translates to:
  /// **'Trotzdem abmelden?'**
  String get signOutUnsyncedTitle;

  /// No description provided for @signOutUnsyncedMessage.
  ///
  /// In de, this message translates to:
  /// **'Ein paar Änderungen sind noch nicht übertragen. Wenn du dich jetzt abmeldest, gehen sie verloren.'**
  String get signOutUnsyncedMessage;

  /// No description provided for @signOutConfirm.
  ///
  /// In de, this message translates to:
  /// **'Trotzdem abmelden'**
  String get signOutConfirm;

  /// No description provided for @signOutStay.
  ///
  /// In de, this message translates to:
  /// **'Angemeldet bleiben'**
  String get signOutStay;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In de, this message translates to:
  /// **'Account wirklich löschen?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In de, this message translates to:
  /// **'Das gilt für alle, die dieses Konto nutzen, und lässt sich nicht rückgängig machen.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In de, this message translates to:
  /// **'Dein Passwort zur Bestätigung'**
  String get deleteAccountPassword;

  /// No description provided for @portions.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Portion} other{{count} Portionen}}'**
  String portions(int count);

  /// No description provided for @pendingCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Änderung wartet auf Netz} other{{count} Änderungen warten auf Netz}}'**
  String pendingCount(int count);

  /// No description provided for @editorMissing.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Eine Angabe fehlt noch.} other{{count} Angaben fehlen noch.}}'**
  String editorMissing(int count);

  /// No description provided for @cookFor.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Für 1 Portion} other{Für {count} Portionen}}'**
  String cookFor(int count);

  /// No description provided for @minutes.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Minute} other{{count} Minuten}}'**
  String minutes(int count);

  /// No description provided for @authVerifyOptionalTitle.
  ///
  /// In de, this message translates to:
  /// **'E-Mail bestätigen'**
  String get authVerifyOptionalTitle;

  /// No description provided for @loadFailedTitle.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt'**
  String get loadFailedTitle;

  /// No description provided for @hours.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Stunde} other{{count} Stunden}}'**
  String hours(int count);

  /// No description provided for @seconds.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Sekunde} other{{count} Sekunden}}'**
  String seconds(int count);

  /// No description provided for @cookTimerStartFor.
  ///
  /// In de, this message translates to:
  /// **'{duration} starten'**
  String cookTimerStartFor(String duration);

  /// No description provided for @cookTimerRemaining.
  ///
  /// In de, this message translates to:
  /// **'Timer, noch {time}'**
  String cookTimerRemaining(String time);

  /// No description provided for @cookNoSteps.
  ///
  /// In de, this message translates to:
  /// **'Dieses Rezept hat noch keine Schritte.'**
  String get cookNoSteps;

  /// No description provided for @recipeLinkFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Seite lässt sich nicht öffnen.'**
  String get recipeLinkFailed;

  /// No description provided for @recipePhotosEmpty.
  ///
  /// In de, this message translates to:
  /// **'Hier gibt es keine Bilder.'**
  String get recipePhotosEmpty;

  /// No description provided for @importFailedTitle.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt'**
  String get importFailedTitle;

  /// No description provided for @importPhotoPreview.
  ///
  /// In de, this message translates to:
  /// **'Dein Foto'**
  String get importPhotoPreview;

  /// No description provided for @photoAccessDenied.
  ///
  /// In de, this message translates to:
  /// **'PlatePal darf nicht auf Kamera oder Fotos zugreifen. Erlaube es in den Einstellungen deines Handys.'**
  String get photoAccessDenied;

  /// No description provided for @editorErrorIngredientName.
  ///
  /// In de, this message translates to:
  /// **'Schreib dazu, welche Zutat das ist.'**
  String get editorErrorIngredientName;

  /// No description provided for @editorPhotoLabel.
  ///
  /// In de, this message translates to:
  /// **'Bild {index}'**
  String editorPhotoLabel(int index);

  /// No description provided for @languageGerman.
  ///
  /// In de, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageEnglish.
  ///
  /// In de, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @authErrorPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort stimmt nicht. Versuch es noch mal.'**
  String get authErrorPassword;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
