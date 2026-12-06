import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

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
    Locale('en'),
    Locale('ms'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Word Battle'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Pick a letter. Beat the clock.'**
  String get tagline;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{count}s'**
  String seconds(int count);

  /// No description provided for @secondsLong.
  ///
  /// In en, this message translates to:
  /// **'{count} seconds'**
  String secondsLong(int count);

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'{count} pts'**
  String points(int count);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorWithCode.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithCode(String message);

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Single player still works.'**
  String get offlineBanner;

  /// No description provided for @serverNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Online play is not configured in this build.'**
  String get serverNotConfigured;

  /// No description provided for @requiresInternet.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer needs an internet connection.'**
  String get requiresInternet;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'One letter, endless words'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Get a random starting letter and a category. Think fast!'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Battle your friends'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 players. Unique answers earn the most points.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Train offline'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Single player works without internet in English and Bahasa Melayu.'**
  String get onboardingBody3;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Play as guest'**
  String get continueAsGuest;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Create one'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccount;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'1 to 24 characters'**
  String get nameInvalid;

  /// No description provided for @checkEmailToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then log in.'**
  String get checkEmailToConfirm;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestMode;

  /// No description provided for @guestAccountNote.
  ///
  /// In en, this message translates to:
  /// **'Guest accounts are anonymous. Create an account to keep your progress across devices.'**
  String get guestAccountNote;

  /// No description provided for @linkGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Link offline games?'**
  String get linkGuestTitle;

  /// No description provided for @linkGuestBody.
  ///
  /// In en, this message translates to:
  /// **'{count} single-player games on this device can be added to your account. They will be uploaded as locally recorded results.'**
  String linkGuestBody(int count);

  /// No description provided for @linkGuestAction.
  ///
  /// In en, this message translates to:
  /// **'Link games'**
  String get linkGuestAction;

  /// No description provided for @linkedGames.
  ///
  /// In en, this message translates to:
  /// **'Linked {count} games'**
  String linkedGames(int count);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @chooseMode.
  ///
  /// In en, this message translates to:
  /// **'Choose a game mode'**
  String get chooseMode;

  /// No description provided for @multiplayerMode.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayerMode;

  /// No description provided for @multiplayerModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Play with friends, family or other players. Create a private room or join using a room code.'**
  String get multiplayerModeDesc;

  /// No description provided for @singlePlayerMode.
  ///
  /// In en, this message translates to:
  /// **'Single Player'**
  String get singlePlayerMode;

  /// No description provided for @singlePlayerModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Play alone, challenge the clock and find as many words as possible.'**
  String get singlePlayerModeDesc;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @myCategories.
  ///
  /// In en, this message translates to:
  /// **'My categories'**
  String get myCategories;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @personalBest.
  ///
  /// In en, this message translates to:
  /// **'Personal best'**
  String get personalBest;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound & haptics'**
  String get soundEffects;

  /// No description provided for @allowPause.
  ///
  /// In en, this message translates to:
  /// **'Allow pausing in single player'**
  String get allowPause;

  /// No description provided for @allowPauseDesc.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 pauses, 60 seconds in total. The letter is hidden while paused.'**
  String get allowPauseDesc;

  /// No description provided for @dictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get dictionary;

  /// No description provided for @dictionaryStatus.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {count} words'**
  String dictionaryStatus(int version, int count);

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @dictionaryUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Dictionary is up to date'**
  String get dictionaryUpToDate;

  /// No description provided for @dictionaryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Dictionary updated'**
  String get dictionaryUpdated;

  /// No description provided for @pendingUploads.
  ///
  /// In en, this message translates to:
  /// **'{count} results waiting to sync'**
  String pendingUploads(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @malay.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Melayu'**
  String get malay;

  /// No description provided for @mixedLanguages.
  ///
  /// In en, this message translates to:
  /// **'BM + English'**
  String get mixedLanguages;

  /// No description provided for @singlePlayerSetup.
  ///
  /// In en, this message translates to:
  /// **'Single player setup'**
  String get singlePlayerSetup;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @selectLetterMode.
  ///
  /// In en, this message translates to:
  /// **'Letter mode'**
  String get selectLetterMode;

  /// No description provided for @selectDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get selectDuration;

  /// No description provided for @selectDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get selectDifficulty;

  /// No description provided for @categoryModeSingle.
  ///
  /// In en, this message translates to:
  /// **'One category'**
  String get categoryModeSingle;

  /// No description provided for @categoryModeMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple categories'**
  String get categoryModeMultiple;

  /// No description provided for @categoryModeRandom.
  ///
  /// In en, this message translates to:
  /// **'Random category'**
  String get categoryModeRandom;

  /// No description provided for @categoryModeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed categories'**
  String get categoryModeMixed;

  /// No description provided for @categoryModeSingleDesc.
  ///
  /// In en, this message translates to:
  /// **'Every word must belong to the chosen category.'**
  String get categoryModeSingleDesc;

  /// No description provided for @categoryModeMultipleDesc.
  ///
  /// In en, this message translates to:
  /// **'A word may belong to any selected category.'**
  String get categoryModeMultipleDesc;

  /// No description provided for @categoryModeRandomDesc.
  ///
  /// In en, this message translates to:
  /// **'We pick one category for you when the game starts.'**
  String get categoryModeRandomDesc;

  /// No description provided for @categoryModeMixedDesc.
  ///
  /// In en, this message translates to:
  /// **'The category changes as you play.'**
  String get categoryModeMixedDesc;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSelection;

  /// No description provided for @letterModeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed letter'**
  String get letterModeFixed;

  /// No description provided for @letterModeFixedDesc.
  ///
  /// In en, this message translates to:
  /// **'One letter for the whole game. Find as many words as you can!'**
  String get letterModeFixedDesc;

  /// No description provided for @letterModePerWord.
  ///
  /// In en, this message translates to:
  /// **'New letter per word'**
  String get letterModePerWord;

  /// No description provided for @letterModePerWordDesc.
  ///
  /// In en, this message translates to:
  /// **'A new letter appears after every accepted answer.'**
  String get letterModePerWordDesc;

  /// No description provided for @letterModePerRound.
  ///
  /// In en, this message translates to:
  /// **'New letter per round'**
  String get letterModePerRound;

  /// No description provided for @letterModePerRoundDesc.
  ///
  /// In en, this message translates to:
  /// **'The letter changes every mini-round.'**
  String get letterModePerRoundDesc;

  /// No description provided for @miniRoundDuration.
  ///
  /// In en, this message translates to:
  /// **'Mini-round length'**
  String get miniRoundDuration;

  /// No description provided for @customDuration.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customDuration;

  /// No description provided for @customDurationHint.
  ///
  /// In en, this message translates to:
  /// **'Seconds (10–3600)'**
  String get customDurationHint;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get difficultyNormal;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyDesc.
  ///
  /// In en, this message translates to:
  /// **'{multiplier}× points · {detail}'**
  String difficultyDesc(String multiplier, String detail);

  /// No description provided for @difficultyEasyDetail.
  ///
  /// In en, this message translates to:
  /// **'common letters only'**
  String get difficultyEasyDetail;

  /// No description provided for @difficultyNormalDetail.
  ///
  /// In en, this message translates to:
  /// **'balanced letters'**
  String get difficultyNormalDetail;

  /// No description provided for @difficultyHardDetail.
  ///
  /// In en, this message translates to:
  /// **'any letter can appear'**
  String get difficultyHardDetail;

  /// No description provided for @validationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Unknown words'**
  String get validationPolicy;

  /// No description provided for @policyStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict dictionary'**
  String get policyStrict;

  /// No description provided for @policyStrictDesc.
  ///
  /// In en, this message translates to:
  /// **'Words not in the dictionary are rejected.'**
  String get policyStrictDesc;

  /// No description provided for @policyPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get policyPractice;

  /// No description provided for @policyPracticeDesc.
  ///
  /// In en, this message translates to:
  /// **'Unknown words are accepted provisionally and marked for review. Practice games do not count as personal bests.'**
  String get policyPracticeDesc;

  /// No description provided for @disabledLetters.
  ///
  /// In en, this message translates to:
  /// **'Excluded letters'**
  String get disabledLetters;

  /// No description provided for @disabledLettersDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap letters you never want to get.'**
  String get disabledLettersDesc;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get instructions;

  /// No description provided for @instructionsBody.
  ///
  /// In en, this message translates to:
  /// **'Type words that start with the letter shown and belong to the category. Each new valid word is worth 10 points, multiplied by the difficulty. Repeated and invalid words score nothing. The game ends when the timer reaches zero.'**
  String get instructionsBody;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @quickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get quickStart;

  /// No description provided for @noCategorySelected.
  ///
  /// In en, this message translates to:
  /// **'Select at least one category'**
  String get noCategorySelected;

  /// No description provided for @invalidDuration.
  ///
  /// In en, this message translates to:
  /// **'Choose between 10 and 3600 seconds'**
  String get invalidDuration;

  /// No description provided for @invalidMiniRound.
  ///
  /// In en, this message translates to:
  /// **'Mini-round must be at least 5 s and shorter than the game'**
  String get invalidMiniRound;

  /// No description provided for @resumeGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfinished game'**
  String get resumeGameTitle;

  /// No description provided for @resumeGameBody.
  ///
  /// In en, this message translates to:
  /// **'A game was interrupted. Resume it (the clock kept running) or end it now?'**
  String get resumeGameBody;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @endGame.
  ///
  /// In en, this message translates to:
  /// **'End game'**
  String get endGame;

  /// No description provided for @startingLetter.
  ///
  /// In en, this message translates to:
  /// **'Starting letter'**
  String get startingLetter;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeft;

  /// No description provided for @typeAWord.
  ///
  /// In en, this message translates to:
  /// **'Type a word starting with {letter}'**
  String typeAWord(String letter);

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @acceptedWords.
  ///
  /// In en, this message translates to:
  /// **'Accepted words'**
  String get acceptedWords;

  /// No description provided for @feedbackValid.
  ///
  /// In en, this message translates to:
  /// **'✓ {word} +{points}'**
  String feedbackValid(String word, int points);

  /// No description provided for @feedbackProvisional.
  ///
  /// In en, this message translates to:
  /// **'? {word} accepted provisionally'**
  String feedbackProvisional(String word);

  /// No description provided for @feedbackDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already used: {word}'**
  String feedbackDuplicate(String word);

  /// No description provided for @feedbackInvalidLetter.
  ///
  /// In en, this message translates to:
  /// **'Must start with {letter}'**
  String feedbackInvalidLetter(String letter);

  /// No description provided for @feedbackInvalidCategory.
  ///
  /// In en, this message translates to:
  /// **'{word} is not in this category'**
  String feedbackInvalidCategory(String word);

  /// No description provided for @feedbackUnknown.
  ///
  /// In en, this message translates to:
  /// **'{word} is not in the dictionary'**
  String feedbackUnknown(String word);

  /// No description provided for @feedbackMalformed.
  ///
  /// In en, this message translates to:
  /// **'Letters, numbers, spaces, - and \' only'**
  String get feedbackMalformed;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @pausesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} pauses left'**
  String pausesLeft(int count);

  /// No description provided for @timeUp.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get timeUp;

  /// No description provided for @newLetter.
  ///
  /// In en, this message translates to:
  /// **'New letter!'**
  String get newLetter;

  /// No description provided for @nextLetterIn.
  ///
  /// In en, this message translates to:
  /// **'Next letter in {seconds}s'**
  String nextLetterIn(int seconds);

  /// No description provided for @quitGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit this game?'**
  String get quitGameTitle;

  /// No description provided for @quitGameBody.
  ///
  /// In en, this message translates to:
  /// **'Your score so far will be saved.'**
  String get quitGameBody;

  /// No description provided for @quit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quit;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @finalScore.
  ///
  /// In en, this message translates to:
  /// **'Final score'**
  String get finalScore;

  /// No description provided for @scoreBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{base} base × {multiplier} = {total}'**
  String scoreBreakdown(int base, String multiplier, int total);

  /// No description provided for @totalValidWords.
  ///
  /// In en, this message translates to:
  /// **'Valid words'**
  String get totalValidWords;

  /// No description provided for @uniqueWords.
  ///
  /// In en, this message translates to:
  /// **'Unique words'**
  String get uniqueWords;

  /// No description provided for @provisionalWords.
  ///
  /// In en, this message translates to:
  /// **'Provisional words'**
  String get provisionalWords;

  /// No description provided for @invalidAttempts.
  ///
  /// In en, this message translates to:
  /// **'Invalid attempts'**
  String get invalidAttempts;

  /// No description provided for @duplicateAttempts.
  ///
  /// In en, this message translates to:
  /// **'Duplicate attempts'**
  String get duplicateAttempts;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @gameDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get gameDuration;

  /// No description provided for @letterHistory.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get letterHistory;

  /// No description provided for @rejectedWords.
  ///
  /// In en, this message translates to:
  /// **'Rejected words'**
  String get rejectedWords;

  /// No description provided for @newPersonalBest.
  ///
  /// In en, this message translates to:
  /// **'New personal best!'**
  String get newPersonalBest;

  /// No description provided for @bestComparison.
  ///
  /// In en, this message translates to:
  /// **'Best: {best} ({diff})'**
  String bestComparison(int best, String diff);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @practiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceLabel;

  /// No description provided for @provisionalLabel.
  ///
  /// In en, this message translates to:
  /// **'provisional'**
  String get provisionalLabel;

  /// No description provided for @verificationLocal.
  ///
  /// In en, this message translates to:
  /// **'Recorded on this device (not verified by the server)'**
  String get verificationLocal;

  /// No description provided for @verificationRechecked.
  ///
  /// In en, this message translates to:
  /// **'Words re-checked by the server'**
  String get verificationRechecked;

  /// No description provided for @verificationMismatch.
  ///
  /// In en, this message translates to:
  /// **'Server dictionary disagrees with this result'**
  String get verificationMismatch;

  /// No description provided for @shareResultText.
  ///
  /// In en, this message translates to:
  /// **'I scored {score} in Word Battle ({category}, letter {letters}) with {words} words!'**
  String shareResultText(int score, String category, String letters, int words);

  /// No description provided for @reason_invalid_letter.
  ///
  /// In en, this message translates to:
  /// **'wrong letter'**
  String get reason_invalid_letter;

  /// No description provided for @reason_invalid_category.
  ///
  /// In en, this message translates to:
  /// **'wrong category'**
  String get reason_invalid_category;

  /// No description provided for @reason_unknown_pending_review.
  ///
  /// In en, this message translates to:
  /// **'not in dictionary'**
  String get reason_unknown_pending_review;

  /// No description provided for @reason_duplicate.
  ///
  /// In en, this message translates to:
  /// **'repeated'**
  String get reason_duplicate;

  /// No description provided for @reason_malformed.
  ///
  /// In en, this message translates to:
  /// **'invalid characters'**
  String get reason_malformed;

  /// No description provided for @reason_empty.
  ///
  /// In en, this message translates to:
  /// **'no answer'**
  String get reason_empty;

  /// No description provided for @singlePlayerHistory.
  ///
  /// In en, this message translates to:
  /// **'Single player history'**
  String get singlePlayerHistory;

  /// No description provided for @noGamesYet.
  ///
  /// In en, this message translates to:
  /// **'No games yet. Play one!'**
  String get noGamesYet;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @allLanguages.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get allLanguages;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @allDurations.
  ///
  /// In en, this message translates to:
  /// **'All durations'**
  String get allDurations;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// No description provided for @totalSessions.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get totalSessions;

  /// No description provided for @highestScore.
  ///
  /// In en, this message translates to:
  /// **'Highest score'**
  String get highestScore;

  /// No description provided for @totalAccepted.
  ///
  /// In en, this message translates to:
  /// **'Words found'**
  String get totalAccepted;

  /// No description provided for @averageAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Average accuracy'**
  String get averageAccuracy;

  /// No description provided for @bestCategory.
  ///
  /// In en, this message translates to:
  /// **'Best category'**
  String get bestCategory;

  /// No description provided for @bestLetter.
  ///
  /// In en, this message translates to:
  /// **'Best letter'**
  String get bestLetter;

  /// No description provided for @bestDuration.
  ///
  /// In en, this message translates to:
  /// **'Best duration'**
  String get bestDuration;

  /// No description provided for @totalPlayTime.
  ///
  /// In en, this message translates to:
  /// **'Total play time'**
  String get totalPlayTime;

  /// No description provided for @multiplayerStats.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayerStats;

  /// No description provided for @singlePlayerStats.
  ///
  /// In en, this message translates to:
  /// **'Single player'**
  String get singlePlayerStats;

  /// No description provided for @totalGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get totalGames;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @totalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get totalPoints;

  /// No description provided for @averageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get averageScore;

  /// No description provided for @uniqueAnswers.
  ///
  /// In en, this message translates to:
  /// **'Unique answers'**
  String get uniqueAnswers;

  /// No description provided for @duplicateAnswers.
  ///
  /// In en, this message translates to:
  /// **'Duplicate answers'**
  String get duplicateAnswers;

  /// No description provided for @ranking.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get ranking;

  /// No description provided for @rankValue.
  ///
  /// In en, this message translates to:
  /// **'#{rank}'**
  String rankValue(int rank);

  /// No description provided for @signInForOnlineStats.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see multiplayer statistics.'**
  String get signInForOnlineStats;

  /// No description provided for @multiplayerHistory.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer games'**
  String get multiplayerHistory;

  /// No description provided for @globalLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Global leaderboard'**
  String get globalLeaderboard;

  /// No description provided for @leaderboardVerifiedNote.
  ///
  /// In en, this message translates to:
  /// **'Single-player ranking uses server re-checked scores only.'**
  String get leaderboardVerifiedNote;

  /// No description provided for @gamesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} games'**
  String gamesCount(int count);

  /// No description provided for @createRoom.
  ///
  /// In en, this message translates to:
  /// **'Create room'**
  String get createRoom;

  /// No description provided for @joinRoom.
  ///
  /// In en, this message translates to:
  /// **'Join room'**
  String get joinRoom;

  /// No description provided for @roomCode.
  ///
  /// In en, this message translates to:
  /// **'Room code'**
  String get roomCode;

  /// No description provided for @roomCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6 characters, e.g. K7PQ2M'**
  String get roomCodeHint;

  /// No description provided for @roomNotFound.
  ///
  /// In en, this message translates to:
  /// **'Room not found. Check the code.'**
  String get roomNotFound;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @avatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatar;

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get rounds;

  /// No description provided for @roundDuration.
  ///
  /// In en, this message translates to:
  /// **'Round length'**
  String get roundDuration;

  /// No description provided for @maxPlayers.
  ///
  /// In en, this message translates to:
  /// **'Max players'**
  String get maxPlayers;

  /// No description provided for @roomLanguage.
  ///
  /// In en, this message translates to:
  /// **'Answer language'**
  String get roomLanguage;

  /// No description provided for @lobby.
  ///
  /// In en, this message translates to:
  /// **'Lobby'**
  String get lobby;

  /// No description provided for @shareRoomCode.
  ///
  /// In en, this message translates to:
  /// **'Join my Word Battle room with code {code}'**
  String shareRoomCode(String code);

  /// No description provided for @playersCount.
  ///
  /// In en, this message translates to:
  /// **'Players {count}/{max}'**
  String playersCount(int count, int max);

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @notReady.
  ///
  /// In en, this message translates to:
  /// **'Not ready'**
  String get notReady;

  /// No description provided for @imReady.
  ///
  /// In en, this message translates to:
  /// **'I\'m ready'**
  String get imReady;

  /// No description provided for @waitingForPlayers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for players…'**
  String get waitingForPlayers;

  /// No description provided for @waitingForHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the host to start…'**
  String get waitingForHost;

  /// No description provided for @everyoneMustBeReady.
  ///
  /// In en, this message translates to:
  /// **'Everyone must be ready'**
  String get everyoneMustBeReady;

  /// No description provided for @needTwoPlayers.
  ///
  /// In en, this message translates to:
  /// **'At least 2 players needed'**
  String get needTwoPlayers;

  /// No description provided for @roomSettings.
  ///
  /// In en, this message translates to:
  /// **'Game settings'**
  String get roomSettings;

  /// No description provided for @leaveRoom.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get leaveRoom;

  /// No description provided for @leaveRoomConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this room?'**
  String get leaveRoomConfirm;

  /// No description provided for @makeHost.
  ///
  /// In en, this message translates to:
  /// **'Make host'**
  String get makeHost;

  /// No description provided for @kick.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get kick;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get you;

  /// No description provided for @online_status.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get online_status;

  /// No description provided for @offline_status.
  ///
  /// In en, this message translates to:
  /// **'away'**
  String get offline_status;

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {current}/{total}'**
  String roundOf(int current, int total);

  /// No description provided for @getReady.
  ///
  /// In en, this message translates to:
  /// **'Get ready…'**
  String get getReady;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @oneAnswerOnly.
  ///
  /// In en, this message translates to:
  /// **'One answer per round — make it unique!'**
  String get oneAnswerOnly;

  /// No description provided for @answerSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Answer locked in: {answer}'**
  String answerSubmitted(String answer);

  /// No description provided for @submittedCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/{total} answered'**
  String submittedCount(int count, int total);

  /// No description provided for @waitingForResults.
  ///
  /// In en, this message translates to:
  /// **'Waiting for results…'**
  String get waitingForResults;

  /// No description provided for @notEligible.
  ///
  /// In en, this message translates to:
  /// **'You joined mid-round. You\'ll play from the next round.'**
  String get notEligible;

  /// No description provided for @roundResults.
  ///
  /// In en, this message translates to:
  /// **'Round results'**
  String get roundResults;

  /// No description provided for @uniqueAnswer.
  ///
  /// In en, this message translates to:
  /// **'Unique!'**
  String get uniqueAnswer;

  /// No description provided for @sharedAnswer.
  ///
  /// In en, this message translates to:
  /// **'Shared by {count}'**
  String sharedAnswer(int count);

  /// No description provided for @noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get noAnswer;

  /// No description provided for @dispute.
  ///
  /// In en, this message translates to:
  /// **'Dispute'**
  String get dispute;

  /// No description provided for @disputeReason.
  ///
  /// In en, this message translates to:
  /// **'Why should this be changed?'**
  String get disputeReason;

  /// No description provided for @disputeAccept.
  ///
  /// In en, this message translates to:
  /// **'Ask to ACCEPT this answer'**
  String get disputeAccept;

  /// No description provided for @disputeReject.
  ///
  /// In en, this message translates to:
  /// **'Ask to REJECT this answer'**
  String get disputeReject;

  /// No description provided for @disputeSent.
  ///
  /// In en, this message translates to:
  /// **'Dispute sent to the host'**
  String get disputeSent;

  /// No description provided for @disputes.
  ///
  /// In en, this message translates to:
  /// **'Disputes'**
  String get disputes;

  /// No description provided for @disputeWindowLeft.
  ///
  /// In en, this message translates to:
  /// **'Disputes close in {seconds}s'**
  String disputeWindowLeft(int seconds);

  /// No description provided for @openDisputes.
  ///
  /// In en, this message translates to:
  /// **'{count} open disputes'**
  String openDisputes(int count);

  /// No description provided for @acceptDispute.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptDispute;

  /// No description provided for @rejectDispute.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectDispute;

  /// No description provided for @answerReview.
  ///
  /// In en, this message translates to:
  /// **'Answer review'**
  String get answerReview;

  /// No description provided for @needsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get needsReview;

  /// No description provided for @reviewAccept.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get reviewAccept;

  /// No description provided for @reviewReject.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get reviewReject;

  /// No description provided for @nextRound.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get nextRound;

  /// No description provided for @seeFinalResults.
  ///
  /// In en, this message translates to:
  /// **'Final results'**
  String get seeFinalResults;

  /// No description provided for @nextRoundSoon.
  ///
  /// In en, this message translates to:
  /// **'Next round starts when the host continues'**
  String get nextRoundSoon;

  /// No description provided for @finalResults.
  ///
  /// In en, this message translates to:
  /// **'Final results'**
  String get finalResults;

  /// No description provided for @winner.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winner;

  /// No description provided for @winners.
  ///
  /// In en, this message translates to:
  /// **'Winners'**
  String get winners;

  /// No description provided for @backToLobby.
  ///
  /// In en, this message translates to:
  /// **'Back to lobby'**
  String get backToLobby;

  /// No description provided for @roomLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Room leaderboard'**
  String get roomLeaderboard;

  /// No description provided for @endGameEarly.
  ///
  /// In en, this message translates to:
  /// **'End game'**
  String get endGameEarly;

  /// No description provided for @endGameConfirm.
  ///
  /// In en, this message translates to:
  /// **'End the game now for everyone?'**
  String get endGameConfirm;

  /// No description provided for @hostChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} is now the host'**
  String hostChanged(String name);

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get reconnecting;

  /// No description provided for @scoringRules.
  ///
  /// In en, this message translates to:
  /// **'Scoring'**
  String get scoringRules;

  /// No description provided for @scoringRulesBody.
  ///
  /// In en, this message translates to:
  /// **'Unique valid answer: points equal to the number of players at round start. Same answer as others: 1 point each. Invalid, empty or late: 0.'**
  String get scoringRulesBody;

  /// No description provided for @categoryManagement.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoryManagement;

  /// No description provided for @defaultCategories.
  ///
  /// In en, this message translates to:
  /// **'Default categories'**
  String get defaultCategories;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get categoryNameEn;

  /// No description provided for @categoryNameMs.
  ///
  /// In en, this message translates to:
  /// **'Name (Bahasa Melayu)'**
  String get categoryNameMs;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @visibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get visibility;

  /// No description provided for @visibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get visibilityPrivate;

  /// No description provided for @visibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get visibilityPublic;

  /// No description provided for @wordList.
  ///
  /// In en, this message translates to:
  /// **'Words (one per line, aliases after |)'**
  String get wordList;

  /// No description provided for @wordListHint.
  ///
  /// In en, this message translates to:
  /// **'Spider-Man | Spiderman'**
  String get wordListHint;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get unarchive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @wordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String wordsCount(int count);

  /// No description provided for @localOnly.
  ///
  /// In en, this message translates to:
  /// **'On this device only'**
  String get localOnly;

  /// No description provided for @noCustomCategories.
  ///
  /// In en, this message translates to:
  /// **'No custom categories yet.'**
  String get noCustomCategories;

  /// No description provided for @categorySaved.
  ///
  /// In en, this message translates to:
  /// **'Category saved'**
  String get categorySaved;

  /// No description provided for @defaultReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Default categories cannot be changed.'**
  String get defaultReadOnly;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get notSignedIn;

  /// No description provided for @err_ROOM_FULL.
  ///
  /// In en, this message translates to:
  /// **'This room is full (10 players).'**
  String get err_ROOM_FULL;

  /// No description provided for @err_ROOM_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Room not found.'**
  String get err_ROOM_NOT_FOUND;

  /// No description provided for @err_NOT_HOST.
  ///
  /// In en, this message translates to:
  /// **'Only the host can do that.'**
  String get err_NOT_HOST;

  /// No description provided for @err_NOT_ROOM_MEMBER.
  ///
  /// In en, this message translates to:
  /// **'You are not in this room.'**
  String get err_NOT_ROOM_MEMBER;

  /// No description provided for @err_PLAYERS_NOT_READY.
  ///
  /// In en, this message translates to:
  /// **'Not everyone is ready.'**
  String get err_PLAYERS_NOT_READY;

  /// No description provided for @err_NOT_ENOUGH_PLAYERS.
  ///
  /// In en, this message translates to:
  /// **'At least 2 players are needed.'**
  String get err_NOT_ENOUGH_PLAYERS;

  /// No description provided for @err_LATE_SUBMISSION.
  ///
  /// In en, this message translates to:
  /// **'Too late — time was up.'**
  String get err_LATE_SUBMISSION;

  /// No description provided for @err_ALREADY_ANSWERED.
  ///
  /// In en, this message translates to:
  /// **'You already answered this round.'**
  String get err_ALREADY_ANSWERED;

  /// No description provided for @err_ROUND_CLOSED.
  ///
  /// In en, this message translates to:
  /// **'This round is closed.'**
  String get err_ROUND_CLOSED;

  /// No description provided for @err_NOT_ELIGIBLE.
  ///
  /// In en, this message translates to:
  /// **'You are not playing in this round.'**
  String get err_NOT_ELIGIBLE;

  /// No description provided for @err_RATE_LIMITED.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment.'**
  String get err_RATE_LIMITED;

  /// No description provided for @err_DISPUTE_WINDOW_CLOSED.
  ///
  /// In en, this message translates to:
  /// **'The dispute window has closed.'**
  String get err_DISPUTE_WINDOW_CLOSED;

  /// No description provided for @err_TOO_MANY_DISPUTES.
  ///
  /// In en, this message translates to:
  /// **'You\'ve raised the maximum disputes this round.'**
  String get err_TOO_MANY_DISPUTES;

  /// No description provided for @err_ALREADY_DISPUTED.
  ///
  /// In en, this message translates to:
  /// **'You already disputed this answer.'**
  String get err_ALREADY_DISPUTED;

  /// No description provided for @err_DISPUTES_PENDING.
  ///
  /// In en, this message translates to:
  /// **'Resolve open disputes first.'**
  String get err_DISPUTES_PENDING;

  /// No description provided for @err_KICKED_FROM_ROOM.
  ///
  /// In en, this message translates to:
  /// **'You were removed from this room.'**
  String get err_KICKED_FROM_ROOM;

  /// No description provided for @err_NOT_AUTHENTICATED.
  ///
  /// In en, this message translates to:
  /// **'Please sign in first.'**
  String get err_NOT_AUTHENTICATED;

  /// No description provided for @err_INVALID_DISPLAY_NAME.
  ///
  /// In en, this message translates to:
  /// **'Display name must be 1–24 characters.'**
  String get err_INVALID_DISPLAY_NAME;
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
      <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
