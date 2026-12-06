// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Word Battle';

  @override
  String get tagline => 'Pick a letter. Beat the clock.';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get continueLabel => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get skip => 'Skip';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Edit';

  @override
  String get share => 'Share';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String seconds(int count) {
    return '${count}s';
  }

  @override
  String secondsLong(int count) {
    return '$count seconds';
  }

  @override
  String points(int count) {
    return '$count pts';
  }

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String errorWithCode(String message) {
    return 'Error: $message';
  }

  @override
  String get offline => 'Offline';

  @override
  String get online => 'Online';

  @override
  String get offlineBanner => 'You are offline. Single player still works.';

  @override
  String get serverNotConfigured =>
      'Online play is not configured in this build.';

  @override
  String get requiresInternet => 'Multiplayer needs an internet connection.';

  @override
  String get onboardingTitle1 => 'One letter, endless words';

  @override
  String get onboardingBody1 =>
      'Get a random starting letter and a category. Think fast!';

  @override
  String get onboardingTitle2 => 'Battle your friends';

  @override
  String get onboardingBody2 =>
      'Up to 10 players. Unique answers earn the most points.';

  @override
  String get onboardingTitle3 => 'Train offline';

  @override
  String get onboardingBody3 =>
      'Single player works without internet in English and Bahasa Melayu.';

  @override
  String get getStarted => 'Get started';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get register => 'Create account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get displayName => 'Display name';

  @override
  String get continueAsGuest => 'Play as guest';

  @override
  String get noAccount => 'No account yet? Create one';

  @override
  String get haveAccount => 'Already have an account? Log in';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get nameInvalid => '1 to 24 characters';

  @override
  String get checkEmailToConfirm =>
      'Check your email to confirm your account, then log in.';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get guestMode => 'Guest';

  @override
  String get guestAccountNote =>
      'Guest accounts are anonymous. Create an account to keep your progress across devices.';

  @override
  String get linkGuestTitle => 'Link offline games?';

  @override
  String linkGuestBody(int count) {
    return '$count single-player games on this device can be added to your account. They will be uploaded as locally recorded results.';
  }

  @override
  String get linkGuestAction => 'Link games';

  @override
  String linkedGames(int count) {
    return 'Linked $count games';
  }

  @override
  String get home => 'Home';

  @override
  String get play => 'Play';

  @override
  String get chooseMode => 'Choose a game mode';

  @override
  String get multiplayerMode => 'Multiplayer';

  @override
  String get multiplayerModeDesc =>
      'Play with friends, family or other players. Create a private room or join using a room code.';

  @override
  String get singlePlayerMode => 'Single Player';

  @override
  String get singlePlayerModeDesc =>
      'Play alone, challenge the clock and find as many words as possible.';

  @override
  String get statistics => 'Statistics';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get history => 'History';

  @override
  String get myCategories => 'My categories';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get personalBest => 'Personal best';

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get soundEffects => 'Sound & haptics';

  @override
  String get allowPause => 'Allow pausing in single player';

  @override
  String get allowPauseDesc =>
      'Up to 3 pauses, 60 seconds in total. The letter is hidden while paused.';

  @override
  String get dictionary => 'Dictionary';

  @override
  String dictionaryStatus(int version, int count) {
    return 'Version $version · $count words';
  }

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get dictionaryUpToDate => 'Dictionary is up to date';

  @override
  String get dictionaryUpdated => 'Dictionary updated';

  @override
  String pendingUploads(int count) {
    return '$count results waiting to sync';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get about => 'About';

  @override
  String get english => 'English';

  @override
  String get malay => 'Bahasa Melayu';

  @override
  String get mixedLanguages => 'BM + English';

  @override
  String get singlePlayerSetup => 'Single player setup';

  @override
  String get selectLanguage => 'Select language';

  @override
  String get selectCategory => 'Select category';

  @override
  String get selectLetterMode => 'Letter mode';

  @override
  String get selectDuration => 'Duration';

  @override
  String get selectDifficulty => 'Difficulty';

  @override
  String get categoryModeSingle => 'One category';

  @override
  String get categoryModeMultiple => 'Multiple categories';

  @override
  String get categoryModeRandom => 'Random category';

  @override
  String get categoryModeMixed => 'Mixed categories';

  @override
  String get categoryModeSingleDesc =>
      'Every word must belong to the chosen category.';

  @override
  String get categoryModeMultipleDesc =>
      'A word may belong to any selected category.';

  @override
  String get categoryModeRandomDesc =>
      'We pick one category for you when the game starts.';

  @override
  String get categoryModeMixedDesc => 'The category changes as you play.';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get clearSelection => 'Clear';

  @override
  String get letterModeFixed => 'Fixed letter';

  @override
  String get letterModeFixedDesc =>
      'One letter for the whole game. Find as many words as you can!';

  @override
  String get letterModePerWord => 'New letter per word';

  @override
  String get letterModePerWordDesc =>
      'A new letter appears after every accepted answer.';

  @override
  String get letterModePerRound => 'New letter per round';

  @override
  String get letterModePerRoundDesc => 'The letter changes every mini-round.';

  @override
  String get miniRoundDuration => 'Mini-round length';

  @override
  String get customDuration => 'Custom';

  @override
  String get customDurationHint => 'Seconds (10–3600)';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyNormal => 'Normal';

  @override
  String get difficultyHard => 'Hard';

  @override
  String difficultyDesc(String multiplier, String detail) {
    return '$multiplier× points · $detail';
  }

  @override
  String get difficultyEasyDetail => 'common letters only';

  @override
  String get difficultyNormalDetail => 'balanced letters';

  @override
  String get difficultyHardDetail => 'any letter can appear';

  @override
  String get validationPolicy => 'Unknown words';

  @override
  String get policyStrict => 'Strict dictionary';

  @override
  String get policyStrictDesc => 'Words not in the dictionary are rejected.';

  @override
  String get policyPractice => 'Practice';

  @override
  String get policyPracticeDesc =>
      'Unknown words are accepted provisionally and marked for review. Practice games do not count as personal bests.';

  @override
  String get disabledLetters => 'Excluded letters';

  @override
  String get disabledLettersDesc => 'Tap letters you never want to get.';

  @override
  String get instructions => 'How to play';

  @override
  String get instructionsBody =>
      'Type words that start with the letter shown and belong to the category. Each new valid word is worth 10 points, multiplied by the difficulty. Repeated and invalid words score nothing. The game ends when the timer reaches zero.';

  @override
  String get startGame => 'Start game';

  @override
  String get quickStart => 'Quick start';

  @override
  String get noCategorySelected => 'Select at least one category';

  @override
  String get invalidDuration => 'Choose between 10 and 3600 seconds';

  @override
  String get invalidMiniRound =>
      'Mini-round must be at least 5 s and shorter than the game';

  @override
  String get resumeGameTitle => 'Unfinished game';

  @override
  String get resumeGameBody =>
      'A game was interrupted. Resume it (the clock kept running) or end it now?';

  @override
  String get resume => 'Resume';

  @override
  String get endGame => 'End game';

  @override
  String get startingLetter => 'Starting letter';

  @override
  String get category => 'Category';

  @override
  String get categories => 'Categories';

  @override
  String get timeLeft => 'Time left';

  @override
  String typeAWord(String letter) {
    return 'Type a word starting with $letter';
  }

  @override
  String get submit => 'Submit';

  @override
  String get score => 'Score';

  @override
  String get words => 'Words';

  @override
  String get acceptedWords => 'Accepted words';

  @override
  String feedbackValid(String word, int points) {
    return '✓ $word +$points';
  }

  @override
  String feedbackProvisional(String word) {
    return '? $word accepted provisionally';
  }

  @override
  String feedbackDuplicate(String word) {
    return 'Already used: $word';
  }

  @override
  String feedbackInvalidLetter(String letter) {
    return 'Must start with $letter';
  }

  @override
  String feedbackInvalidCategory(String word) {
    return '$word is not in this category';
  }

  @override
  String feedbackUnknown(String word) {
    return '$word is not in the dictionary';
  }

  @override
  String get feedbackMalformed => 'Letters, numbers, spaces, - and \' only';

  @override
  String get paused => 'Paused';

  @override
  String get pause => 'Pause';

  @override
  String pausesLeft(int count) {
    return '$count pauses left';
  }

  @override
  String get timeUp => 'Time\'s up!';

  @override
  String get newLetter => 'New letter!';

  @override
  String nextLetterIn(int seconds) {
    return 'Next letter in ${seconds}s';
  }

  @override
  String get quitGameTitle => 'Quit this game?';

  @override
  String get quitGameBody => 'Your score so far will be saved.';

  @override
  String get quit => 'Quit';

  @override
  String get results => 'Results';

  @override
  String get finalScore => 'Final score';

  @override
  String scoreBreakdown(int base, String multiplier, int total) {
    return '$base base × $multiplier = $total';
  }

  @override
  String get totalValidWords => 'Valid words';

  @override
  String get uniqueWords => 'Unique words';

  @override
  String get provisionalWords => 'Provisional words';

  @override
  String get invalidAttempts => 'Invalid attempts';

  @override
  String get duplicateAttempts => 'Duplicate attempts';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get gameDuration => 'Duration';

  @override
  String get letterHistory => 'Letters';

  @override
  String get rejectedWords => 'Rejected words';

  @override
  String get newPersonalBest => 'New personal best!';

  @override
  String bestComparison(int best, String diff) {
    return 'Best: $best ($diff)';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String get practiceLabel => 'Practice';

  @override
  String get provisionalLabel => 'provisional';

  @override
  String get verificationLocal =>
      'Recorded on this device (not verified by the server)';

  @override
  String get verificationRechecked => 'Words re-checked by the server';

  @override
  String get verificationMismatch =>
      'Server dictionary disagrees with this result';

  @override
  String shareResultText(
    int score,
    String category,
    String letters,
    int words,
  ) {
    return 'I scored $score in Word Battle ($category, letter $letters) with $words words!';
  }

  @override
  String get reason_invalid_letter => 'wrong letter';

  @override
  String get reason_invalid_category => 'wrong category';

  @override
  String get reason_unknown_pending_review => 'not in dictionary';

  @override
  String get reason_duplicate => 'repeated';

  @override
  String get reason_malformed => 'invalid characters';

  @override
  String get reason_empty => 'no answer';

  @override
  String get singlePlayerHistory => 'Single player history';

  @override
  String get noGamesYet => 'No games yet. Play one!';

  @override
  String get filters => 'Filters';

  @override
  String get allLanguages => 'All languages';

  @override
  String get allCategories => 'All categories';

  @override
  String get allDurations => 'All durations';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get allTime => 'All time';

  @override
  String get totalSessions => 'Games played';

  @override
  String get highestScore => 'Highest score';

  @override
  String get totalAccepted => 'Words found';

  @override
  String get averageAccuracy => 'Average accuracy';

  @override
  String get bestCategory => 'Best category';

  @override
  String get bestLetter => 'Best letter';

  @override
  String get bestDuration => 'Best duration';

  @override
  String get totalPlayTime => 'Total play time';

  @override
  String get multiplayerStats => 'Multiplayer';

  @override
  String get singlePlayerStats => 'Single player';

  @override
  String get totalGames => 'Games';

  @override
  String get wins => 'Wins';

  @override
  String get totalPoints => 'Total points';

  @override
  String get averageScore => 'Average score';

  @override
  String get uniqueAnswers => 'Unique answers';

  @override
  String get duplicateAnswers => 'Duplicate answers';

  @override
  String get ranking => 'Ranking';

  @override
  String rankValue(int rank) {
    return '#$rank';
  }

  @override
  String get signInForOnlineStats => 'Sign in to see multiplayer statistics.';

  @override
  String get multiplayerHistory => 'Multiplayer games';

  @override
  String get globalLeaderboard => 'Global leaderboard';

  @override
  String get leaderboardVerifiedNote =>
      'Single-player ranking uses server re-checked scores only.';

  @override
  String gamesCount(int count) {
    return '$count games';
  }

  @override
  String get createRoom => 'Create room';

  @override
  String get joinRoom => 'Join room';

  @override
  String get roomCode => 'Room code';

  @override
  String get roomCodeHint => '6 characters, e.g. K7PQ2M';

  @override
  String get roomNotFound => 'Room not found. Check the code.';

  @override
  String get join => 'Join';

  @override
  String get avatar => 'Avatar';

  @override
  String get rounds => 'Rounds';

  @override
  String get roundDuration => 'Round length';

  @override
  String get maxPlayers => 'Max players';

  @override
  String get roomLanguage => 'Answer language';

  @override
  String get lobby => 'Lobby';

  @override
  String shareRoomCode(String code) {
    return 'Join my Word Battle room with code $code';
  }

  @override
  String playersCount(int count, int max) {
    return 'Players $count/$max';
  }

  @override
  String get host => 'Host';

  @override
  String get ready => 'Ready';

  @override
  String get notReady => 'Not ready';

  @override
  String get imReady => 'I\'m ready';

  @override
  String get waitingForPlayers => 'Waiting for players…';

  @override
  String get waitingForHost => 'Waiting for the host to start…';

  @override
  String get everyoneMustBeReady => 'Everyone must be ready';

  @override
  String get needTwoPlayers => 'At least 2 players needed';

  @override
  String get roomSettings => 'Game settings';

  @override
  String get leaveRoom => 'Leave room';

  @override
  String get leaveRoomConfirm => 'Leave this room?';

  @override
  String get makeHost => 'Make host';

  @override
  String get kick => 'Remove';

  @override
  String get you => 'you';

  @override
  String get online_status => 'online';

  @override
  String get offline_status => 'away';

  @override
  String roundOf(int current, int total) {
    return 'Round $current/$total';
  }

  @override
  String get getReady => 'Get ready…';

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get oneAnswerOnly => 'One answer per round — make it unique!';

  @override
  String answerSubmitted(String answer) {
    return 'Answer locked in: $answer';
  }

  @override
  String submittedCount(int count, int total) {
    return '$count/$total answered';
  }

  @override
  String get waitingForResults => 'Waiting for results…';

  @override
  String get notEligible =>
      'You joined mid-round. You\'ll play from the next round.';

  @override
  String get roundResults => 'Round results';

  @override
  String get uniqueAnswer => 'Unique!';

  @override
  String sharedAnswer(int count) {
    return 'Shared by $count';
  }

  @override
  String get noAnswer => 'No answer';

  @override
  String get dispute => 'Dispute';

  @override
  String get disputeReason => 'Why should this be changed?';

  @override
  String get disputeAccept => 'Ask to ACCEPT this answer';

  @override
  String get disputeReject => 'Ask to REJECT this answer';

  @override
  String get disputeSent => 'Dispute sent to the host';

  @override
  String get disputes => 'Disputes';

  @override
  String disputeWindowLeft(int seconds) {
    return 'Disputes close in ${seconds}s';
  }

  @override
  String openDisputes(int count) {
    return '$count open disputes';
  }

  @override
  String get acceptDispute => 'Accept';

  @override
  String get rejectDispute => 'Reject';

  @override
  String get answerReview => 'Answer review';

  @override
  String get needsReview => 'Needs review';

  @override
  String get reviewAccept => 'Valid';

  @override
  String get reviewReject => 'Invalid';

  @override
  String get nextRound => 'Next round';

  @override
  String get seeFinalResults => 'Final results';

  @override
  String get nextRoundSoon => 'Next round starts when the host continues';

  @override
  String get finalResults => 'Final results';

  @override
  String get winner => 'Winner';

  @override
  String get winners => 'Winners';

  @override
  String get backToLobby => 'Back to lobby';

  @override
  String get roomLeaderboard => 'Room leaderboard';

  @override
  String get endGameEarly => 'End game';

  @override
  String get endGameConfirm => 'End the game now for everyone?';

  @override
  String hostChanged(String name) {
    return '$name is now the host';
  }

  @override
  String get reconnecting => 'Reconnecting…';

  @override
  String get scoringRules => 'Scoring';

  @override
  String get scoringRulesBody =>
      'Unique valid answer: points equal to the number of players at round start. Same answer as others: 1 point each. Invalid, empty or late: 0.';

  @override
  String get categoryManagement => 'Categories';

  @override
  String get defaultCategories => 'Default categories';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryNameEn => 'Name (English)';

  @override
  String get categoryNameMs => 'Name (Bahasa Melayu)';

  @override
  String get description => 'Description';

  @override
  String get visibility => 'Visibility';

  @override
  String get visibilityPrivate => 'Private';

  @override
  String get visibilityPublic => 'Public';

  @override
  String get wordList => 'Words (one per line, aliases after |)';

  @override
  String get wordListHint => 'Spider-Man | Spiderman';

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Restore';

  @override
  String get archived => 'Archived';

  @override
  String wordsCount(int count) {
    return '$count words';
  }

  @override
  String get localOnly => 'On this device only';

  @override
  String get noCustomCategories => 'No custom categories yet.';

  @override
  String get categorySaved => 'Category saved';

  @override
  String get defaultReadOnly => 'Default categories cannot be changed.';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get err_ROOM_FULL => 'This room is full (10 players).';

  @override
  String get err_ROOM_NOT_FOUND => 'Room not found.';

  @override
  String get err_NOT_HOST => 'Only the host can do that.';

  @override
  String get err_NOT_ROOM_MEMBER => 'You are not in this room.';

  @override
  String get err_PLAYERS_NOT_READY => 'Not everyone is ready.';

  @override
  String get err_NOT_ENOUGH_PLAYERS => 'At least 2 players are needed.';

  @override
  String get err_LATE_SUBMISSION => 'Too late — time was up.';

  @override
  String get err_ALREADY_ANSWERED => 'You already answered this round.';

  @override
  String get err_ROUND_CLOSED => 'This round is closed.';

  @override
  String get err_NOT_ELIGIBLE => 'You are not playing in this round.';

  @override
  String get err_RATE_LIMITED => 'Too many attempts. Wait a moment.';

  @override
  String get err_DISPUTE_WINDOW_CLOSED => 'The dispute window has closed.';

  @override
  String get err_TOO_MANY_DISPUTES =>
      'You\'ve raised the maximum disputes this round.';

  @override
  String get err_ALREADY_DISPUTED => 'You already disputed this answer.';

  @override
  String get err_DISPUTES_PENDING => 'Resolve open disputes first.';

  @override
  String get err_KICKED_FROM_ROOM => 'You were removed from this room.';

  @override
  String get err_NOT_AUTHENTICATED => 'Please sign in first.';

  @override
  String get err_INVALID_DISPLAY_NAME =>
      'Display name must be 1–24 characters.';
}
