// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appTitle => 'Word Battle';

  @override
  String get tagline => 'Pilih huruf. Kalahkan masa.';

  @override
  String get loading => 'Memuatkan…';

  @override
  String get retry => 'Cuba lagi';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get delete => 'Padam';

  @override
  String get close => 'Tutup';

  @override
  String get continueLabel => 'Teruskan';

  @override
  String get back => 'Kembali';

  @override
  String get next => 'Seterusnya';

  @override
  String get done => 'Selesai';

  @override
  String get skip => 'Langkau';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Sunting';

  @override
  String get share => 'Kongsi';

  @override
  String get copy => 'Salin';

  @override
  String get copied => 'Disalin ke papan keratan';

  @override
  String seconds(int count) {
    return '${count}s';
  }

  @override
  String secondsLong(int count) {
    return '$count saat';
  }

  @override
  String points(int count) {
    return '$count mata';
  }

  @override
  String get errorGeneric => 'Sesuatu tidak kena. Sila cuba lagi.';

  @override
  String errorWithCode(String message) {
    return 'Ralat: $message';
  }

  @override
  String get offline => 'Luar talian';

  @override
  String get online => 'Dalam talian';

  @override
  String get offlineBanner =>
      'Anda di luar talian. Mod seorang pemain masih berfungsi.';

  @override
  String get serverNotConfigured =>
      'Permainan dalam talian tidak dikonfigurasi dalam binaan ini.';

  @override
  String get requiresInternet =>
      'Mod berbilang pemain memerlukan sambungan internet.';

  @override
  String get onboardingTitle1 => 'Satu huruf, perkataan tanpa had';

  @override
  String get onboardingBody1 =>
      'Dapatkan huruf permulaan rawak dan satu kategori. Fikir dengan pantas!';

  @override
  String get onboardingTitle2 => 'Bertarung dengan rakan';

  @override
  String get onboardingBody2 =>
      'Sehingga 10 pemain. Jawapan unik mendapat mata paling banyak.';

  @override
  String get onboardingTitle3 => 'Berlatih di luar talian';

  @override
  String get onboardingBody3 =>
      'Mod seorang pemain berfungsi tanpa internet dalam Bahasa Inggeris dan Bahasa Melayu.';

  @override
  String get getStarted => 'Mula';

  @override
  String get login => 'Log masuk';

  @override
  String get logout => 'Log keluar';

  @override
  String get register => 'Cipta akaun';

  @override
  String get email => 'E-mel';

  @override
  String get password => 'Kata laluan';

  @override
  String get displayName => 'Nama paparan';

  @override
  String get continueAsGuest => 'Main sebagai tetamu';

  @override
  String get noAccount => 'Belum ada akaun? Cipta satu';

  @override
  String get haveAccount => 'Sudah ada akaun? Log masuk';

  @override
  String get invalidEmail => 'Masukkan e-mel yang sah';

  @override
  String get passwordTooShort => 'Sekurang-kurangnya 8 aksara';

  @override
  String get nameInvalid => '1 hingga 24 aksara';

  @override
  String get checkEmailToConfirm =>
      'Semak e-mel anda untuk mengesahkan akaun, kemudian log masuk.';

  @override
  String signedInAs(String name) {
    return 'Log masuk sebagai $name';
  }

  @override
  String get guestMode => 'Tetamu';

  @override
  String get guestAccountNote =>
      'Akaun tetamu adalah tanpa nama. Cipta akaun untuk menyimpan kemajuan anda merentas peranti.';

  @override
  String get linkGuestTitle => 'Pautkan permainan luar talian?';

  @override
  String linkGuestBody(int count) {
    return '$count permainan seorang pemain pada peranti ini boleh ditambah ke akaun anda. Ia akan dimuat naik sebagai keputusan yang direkod secara tempatan.';
  }

  @override
  String get linkGuestAction => 'Pautkan permainan';

  @override
  String linkedGames(int count) {
    return '$count permainan dipautkan';
  }

  @override
  String get home => 'Utama';

  @override
  String get play => 'Main';

  @override
  String get chooseMode => 'Pilih mod permainan';

  @override
  String get multiplayerMode => 'Berbilang Pemain';

  @override
  String get multiplayerModeDesc =>
      'Main bersama rakan, keluarga atau pemain lain. Cipta bilik peribadi atau sertai dengan kod bilik.';

  @override
  String get singlePlayerMode => 'Seorang Pemain';

  @override
  String get singlePlayerModeDesc =>
      'Main sendirian, cabar masa dan cari seberapa banyak perkataan yang boleh.';

  @override
  String get statistics => 'Statistik';

  @override
  String get leaderboard => 'Papan Pendahulu';

  @override
  String get history => 'Sejarah';

  @override
  String get myCategories => 'Kategori saya';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Tetapan';

  @override
  String get personalBest => 'Rekod peribadi';

  @override
  String get language => 'Bahasa';

  @override
  String get appLanguage => 'Bahasa aplikasi';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Cerah';

  @override
  String get themeDark => 'Gelap';

  @override
  String get soundEffects => 'Bunyi & getaran';

  @override
  String get allowPause => 'Benarkan jeda dalam mod seorang pemain';

  @override
  String get allowPauseDesc =>
      'Sehingga 3 kali jeda, jumlah 60 saat. Huruf disembunyikan semasa jeda.';

  @override
  String get dictionary => 'Kamus';

  @override
  String dictionaryStatus(int version, int count) {
    return 'Versi $version · $count perkataan';
  }

  @override
  String get checkForUpdates => 'Semak kemas kini';

  @override
  String get dictionaryUpToDate => 'Kamus sudah terkini';

  @override
  String get dictionaryUpdated => 'Kamus dikemas kini';

  @override
  String pendingUploads(int count) {
    return '$count keputusan menunggu penyegerakan';
  }

  @override
  String get syncNow => 'Segerak sekarang';

  @override
  String get about => 'Perihal';

  @override
  String get english => 'Bahasa Inggeris';

  @override
  String get malay => 'Bahasa Melayu';

  @override
  String get mixedLanguages => 'BM + Inggeris';

  @override
  String get singlePlayerSetup => 'Tetapan seorang pemain';

  @override
  String get selectLanguage => 'Pilih bahasa';

  @override
  String get selectCategory => 'Pilih kategori';

  @override
  String get selectLetterMode => 'Mod huruf';

  @override
  String get selectDuration => 'Tempoh';

  @override
  String get selectDifficulty => 'Kesukaran';

  @override
  String get categoryModeSingle => 'Satu kategori';

  @override
  String get categoryModeMultiple => 'Pelbagai kategori';

  @override
  String get categoryModeRandom => 'Kategori rawak';

  @override
  String get categoryModeMixed => 'Kategori bercampur';

  @override
  String get categoryModeSingleDesc =>
      'Setiap perkataan mesti tergolong dalam kategori yang dipilih.';

  @override
  String get categoryModeMultipleDesc =>
      'Perkataan boleh tergolong dalam mana-mana kategori yang dipilih.';

  @override
  String get categoryModeRandomDesc =>
      'Kami pilih satu kategori untuk anda apabila permainan bermula.';

  @override
  String get categoryModeMixedDesc => 'Kategori bertukar semasa anda bermain.';

  @override
  String selectedCount(int count) {
    return '$count dipilih';
  }

  @override
  String get selectAll => 'Pilih semua';

  @override
  String get clearSelection => 'Kosongkan';

  @override
  String get letterModeFixed => 'Huruf tetap';

  @override
  String get letterModeFixedDesc =>
      'Satu huruf untuk keseluruhan permainan. Cari seberapa banyak perkataan!';

  @override
  String get letterModePerWord => 'Huruf baharu setiap perkataan';

  @override
  String get letterModePerWordDesc =>
      'Huruf baharu muncul selepas setiap jawapan diterima.';

  @override
  String get letterModePerRound => 'Huruf baharu setiap pusingan';

  @override
  String get letterModePerRoundDesc => 'Huruf bertukar setiap pusingan mini.';

  @override
  String get miniRoundDuration => 'Tempoh pusingan mini';

  @override
  String get customDuration => 'Tersuai';

  @override
  String get customDurationHint => 'Saat (10–3600)';

  @override
  String get difficultyEasy => 'Mudah';

  @override
  String get difficultyNormal => 'Biasa';

  @override
  String get difficultyHard => 'Sukar';

  @override
  String difficultyDesc(String multiplier, String detail) {
    return '$multiplier× mata · $detail';
  }

  @override
  String get difficultyEasyDetail => 'huruf biasa sahaja';

  @override
  String get difficultyNormalDetail => 'huruf seimbang';

  @override
  String get difficultyHardDetail => 'sebarang huruf boleh muncul';

  @override
  String get validationPolicy => 'Perkataan tidak dikenali';

  @override
  String get policyStrict => 'Kamus ketat';

  @override
  String get policyStrictDesc => 'Perkataan yang tiada dalam kamus ditolak.';

  @override
  String get policyPractice => 'Latihan';

  @override
  String get policyPracticeDesc =>
      'Perkataan tidak dikenali diterima secara sementara dan ditanda untuk semakan. Permainan latihan tidak dikira sebagai rekod peribadi.';

  @override
  String get disabledLetters => 'Huruf dikecualikan';

  @override
  String get disabledLettersDesc => 'Ketik huruf yang anda tidak mahu dapat.';

  @override
  String get instructions => 'Cara bermain';

  @override
  String get instructionsBody =>
      'Taip perkataan yang bermula dengan huruf yang ditunjukkan dan tergolong dalam kategori. Setiap perkataan sah yang baharu bernilai 10 mata, didarab dengan kesukaran. Perkataan berulang dan tidak sah tidak mendapat mata. Permainan tamat apabila pemasa sampai sifar.';

  @override
  String get startGame => 'Mula permainan';

  @override
  String get quickStart => 'Mula pantas';

  @override
  String get noCategorySelected => 'Pilih sekurang-kurangnya satu kategori';

  @override
  String get invalidDuration => 'Pilih antara 10 hingga 3600 saat';

  @override
  String get invalidMiniRound =>
      'Pusingan mini mesti sekurang-kurangnya 5 s dan lebih pendek daripada permainan';

  @override
  String get resumeGameTitle => 'Permainan belum selesai';

  @override
  String get resumeGameBody =>
      'Satu permainan terganggu. Sambung semula (masa terus berjalan) atau tamatkan sekarang?';

  @override
  String get resume => 'Sambung';

  @override
  String get endGame => 'Tamatkan permainan';

  @override
  String get startingLetter => 'Huruf permulaan';

  @override
  String get category => 'Kategori';

  @override
  String get categories => 'Kategori';

  @override
  String get timeLeft => 'Baki masa';

  @override
  String typeAWord(String letter) {
    return 'Taip perkataan bermula dengan $letter';
  }

  @override
  String get submit => 'Hantar';

  @override
  String get score => 'Markah';

  @override
  String get words => 'Perkataan';

  @override
  String get acceptedWords => 'Perkataan diterima';

  @override
  String feedbackValid(String word, int points) {
    return '✓ $word +$points';
  }

  @override
  String feedbackProvisional(String word) {
    return '? $word diterima sementara';
  }

  @override
  String feedbackDuplicate(String word) {
    return 'Sudah digunakan: $word';
  }

  @override
  String feedbackInvalidLetter(String letter) {
    return 'Mesti bermula dengan $letter';
  }

  @override
  String feedbackInvalidCategory(String word) {
    return '$word bukan dalam kategori ini';
  }

  @override
  String feedbackUnknown(String word) {
    return '$word tiada dalam kamus';
  }

  @override
  String get feedbackMalformed => 'Huruf, nombor, ruang, - dan \' sahaja';

  @override
  String get paused => 'Dijeda';

  @override
  String get pause => 'Jeda';

  @override
  String pausesLeft(int count) {
    return '$count jeda lagi';
  }

  @override
  String get timeUp => 'Masa tamat!';

  @override
  String get newLetter => 'Huruf baharu!';

  @override
  String nextLetterIn(int seconds) {
    return 'Huruf seterusnya dalam ${seconds}s';
  }

  @override
  String get quitGameTitle => 'Keluar dari permainan ini?';

  @override
  String get quitGameBody => 'Markah anda setakat ini akan disimpan.';

  @override
  String get quit => 'Keluar';

  @override
  String get results => 'Keputusan';

  @override
  String get finalScore => 'Markah akhir';

  @override
  String scoreBreakdown(int base, String multiplier, int total) {
    return '$base asas × $multiplier = $total';
  }

  @override
  String get totalValidWords => 'Perkataan sah';

  @override
  String get uniqueWords => 'Perkataan unik';

  @override
  String get provisionalWords => 'Perkataan sementara';

  @override
  String get invalidAttempts => 'Cubaan tidak sah';

  @override
  String get duplicateAttempts => 'Cubaan berulang';

  @override
  String get accuracy => 'Ketepatan';

  @override
  String get gameDuration => 'Tempoh';

  @override
  String get letterHistory => 'Huruf';

  @override
  String get rejectedWords => 'Perkataan ditolak';

  @override
  String get newPersonalBest => 'Rekod peribadi baharu!';

  @override
  String bestComparison(int best, String diff) {
    return 'Terbaik: $best ($diff)';
  }

  @override
  String get playAgain => 'Main lagi';

  @override
  String get practiceLabel => 'Latihan';

  @override
  String get provisionalLabel => 'sementara';

  @override
  String get verificationLocal =>
      'Direkod pada peranti ini (tidak disahkan oleh pelayan)';

  @override
  String get verificationRechecked => 'Perkataan disemak semula oleh pelayan';

  @override
  String get verificationMismatch =>
      'Kamus pelayan tidak bersetuju dengan keputusan ini';

  @override
  String shareResultText(
    int score,
    String category,
    String letters,
    int words,
  ) {
    return 'Saya dapat $score mata dalam Word Battle ($category, huruf $letters) dengan $words perkataan!';
  }

  @override
  String get reason_invalid_letter => 'huruf salah';

  @override
  String get reason_invalid_category => 'kategori salah';

  @override
  String get reason_unknown_pending_review => 'tiada dalam kamus';

  @override
  String get reason_duplicate => 'berulang';

  @override
  String get reason_malformed => 'aksara tidak sah';

  @override
  String get reason_empty => 'tiada jawapan';

  @override
  String get singlePlayerHistory => 'Sejarah seorang pemain';

  @override
  String get noGamesYet => 'Belum ada permainan. Mainlah!';

  @override
  String get filters => 'Penapis';

  @override
  String get allLanguages => 'Semua bahasa';

  @override
  String get allCategories => 'Semua kategori';

  @override
  String get allDurations => 'Semua tempoh';

  @override
  String get last7Days => '7 hari lepas';

  @override
  String get last30Days => '30 hari lepas';

  @override
  String get allTime => 'Sepanjang masa';

  @override
  String get totalSessions => 'Permainan dimainkan';

  @override
  String get highestScore => 'Markah tertinggi';

  @override
  String get totalAccepted => 'Perkataan dijumpai';

  @override
  String get averageAccuracy => 'Purata ketepatan';

  @override
  String get bestCategory => 'Kategori terbaik';

  @override
  String get bestLetter => 'Huruf terbaik';

  @override
  String get bestDuration => 'Tempoh terbaik';

  @override
  String get totalPlayTime => 'Jumlah masa bermain';

  @override
  String get multiplayerStats => 'Berbilang pemain';

  @override
  String get singlePlayerStats => 'Seorang pemain';

  @override
  String get totalGames => 'Permainan';

  @override
  String get wins => 'Kemenangan';

  @override
  String get totalPoints => 'Jumlah mata';

  @override
  String get averageScore => 'Purata markah';

  @override
  String get uniqueAnswers => 'Jawapan unik';

  @override
  String get duplicateAnswers => 'Jawapan berulang';

  @override
  String get ranking => 'Kedudukan';

  @override
  String rankValue(int rank) {
    return '#$rank';
  }

  @override
  String get signInForOnlineStats =>
      'Log masuk untuk melihat statistik berbilang pemain.';

  @override
  String get multiplayerHistory => 'Permainan berbilang pemain';

  @override
  String get globalLeaderboard => 'Papan pendahulu global';

  @override
  String get leaderboardVerifiedNote =>
      'Kedudukan seorang pemain menggunakan markah yang disemak semula oleh pelayan sahaja.';

  @override
  String gamesCount(int count) {
    return '$count permainan';
  }

  @override
  String get createRoom => 'Cipta bilik';

  @override
  String get joinRoom => 'Sertai bilik';

  @override
  String get roomCode => 'Kod bilik';

  @override
  String get roomCodeHint => '6 aksara, cth. K7PQ2M';

  @override
  String get roomNotFound => 'Bilik tidak dijumpai. Semak kod.';

  @override
  String get join => 'Sertai';

  @override
  String get avatar => 'Avatar';

  @override
  String get rounds => 'Pusingan';

  @override
  String get roundDuration => 'Tempoh pusingan';

  @override
  String get maxPlayers => 'Pemain maksimum';

  @override
  String get roomLanguage => 'Bahasa jawapan';

  @override
  String get lobby => 'Lobi';

  @override
  String shareRoomCode(String code) {
    return 'Sertai bilik Word Battle saya dengan kod $code';
  }

  @override
  String playersCount(int count, int max) {
    return 'Pemain $count/$max';
  }

  @override
  String get host => 'Hos';

  @override
  String get ready => 'Sedia';

  @override
  String get notReady => 'Belum sedia';

  @override
  String get imReady => 'Saya sedia';

  @override
  String get waitingForPlayers => 'Menunggu pemain…';

  @override
  String get waitingForHost => 'Menunggu hos untuk mula…';

  @override
  String get everyoneMustBeReady => 'Semua mesti bersedia';

  @override
  String get needTwoPlayers => 'Sekurang-kurangnya 2 pemain diperlukan';

  @override
  String get roomSettings => 'Tetapan permainan';

  @override
  String get leaveRoom => 'Tinggalkan bilik';

  @override
  String get leaveRoomConfirm => 'Tinggalkan bilik ini?';

  @override
  String get makeHost => 'Jadikan hos';

  @override
  String get kick => 'Keluarkan';

  @override
  String get you => 'anda';

  @override
  String get online_status => 'dalam talian';

  @override
  String get offline_status => 'tiada';

  @override
  String roundOf(int current, int total) {
    return 'Pusingan $current/$total';
  }

  @override
  String get getReady => 'Bersedia…';

  @override
  String get yourAnswer => 'Jawapan anda';

  @override
  String get oneAnswerOnly => 'Satu jawapan setiap pusingan — jadikan ia unik!';

  @override
  String answerSubmitted(String answer) {
    return 'Jawapan dikunci: $answer';
  }

  @override
  String submittedCount(int count, int total) {
    return '$count/$total telah menjawab';
  }

  @override
  String get waitingForResults => 'Menunggu keputusan…';

  @override
  String get notEligible =>
      'Anda sertai di tengah pusingan. Anda akan bermain dari pusingan seterusnya.';

  @override
  String get roundResults => 'Keputusan pusingan';

  @override
  String get uniqueAnswer => 'Unik!';

  @override
  String sharedAnswer(int count) {
    return 'Dikongsi oleh $count';
  }

  @override
  String get noAnswer => 'Tiada jawapan';

  @override
  String get dispute => 'Pertikai';

  @override
  String get disputeReason => 'Mengapa ini patut diubah?';

  @override
  String get disputeAccept => 'Minta jawapan ini DITERIMA';

  @override
  String get disputeReject => 'Minta jawapan ini DITOLAK';

  @override
  String get disputeSent => 'Pertikaian dihantar kepada hos';

  @override
  String get disputes => 'Pertikaian';

  @override
  String disputeWindowLeft(int seconds) {
    return 'Pertikaian ditutup dalam ${seconds}s';
  }

  @override
  String openDisputes(int count) {
    return '$count pertikaian terbuka';
  }

  @override
  String get acceptDispute => 'Terima';

  @override
  String get rejectDispute => 'Tolak';

  @override
  String get answerReview => 'Semakan jawapan';

  @override
  String get needsReview => 'Perlu disemak';

  @override
  String get reviewAccept => 'Sah';

  @override
  String get reviewReject => 'Tidak sah';

  @override
  String get nextRound => 'Pusingan seterusnya';

  @override
  String get seeFinalResults => 'Keputusan akhir';

  @override
  String get nextRoundSoon =>
      'Pusingan seterusnya bermula apabila hos meneruskan';

  @override
  String get finalResults => 'Keputusan akhir';

  @override
  String get winner => 'Pemenang';

  @override
  String get winners => 'Pemenang';

  @override
  String get backToLobby => 'Kembali ke lobi';

  @override
  String get roomLeaderboard => 'Papan pendahulu bilik';

  @override
  String get endGameEarly => 'Tamatkan permainan';

  @override
  String get endGameConfirm => 'Tamatkan permainan sekarang untuk semua?';

  @override
  String hostChanged(String name) {
    return '$name kini hos';
  }

  @override
  String get reconnecting => 'Menyambung semula…';

  @override
  String get scoringRules => 'Pemarkahan';

  @override
  String get scoringRulesBody =>
      'Jawapan sah yang unik: mata sama dengan bilangan pemain pada permulaan pusingan. Jawapan sama dengan orang lain: 1 mata setiap seorang. Tidak sah, kosong atau lewat: 0.';

  @override
  String get categoryManagement => 'Kategori';

  @override
  String get defaultCategories => 'Kategori lalai';

  @override
  String get newCategory => 'Kategori baharu';

  @override
  String get editCategory => 'Sunting kategori';

  @override
  String get categoryNameEn => 'Nama (Inggeris)';

  @override
  String get categoryNameMs => 'Nama (Bahasa Melayu)';

  @override
  String get description => 'Penerangan';

  @override
  String get visibility => 'Keterlihatan';

  @override
  String get visibilityPrivate => 'Peribadi';

  @override
  String get visibilityPublic => 'Awam';

  @override
  String get wordList => 'Perkataan (satu setiap baris, alias selepas |)';

  @override
  String get wordListHint => 'Spider-Man | Spiderman';

  @override
  String get archive => 'Arkib';

  @override
  String get unarchive => 'Pulihkan';

  @override
  String get archived => 'Diarkib';

  @override
  String wordsCount(int count) {
    return '$count perkataan';
  }

  @override
  String get localOnly => 'Pada peranti ini sahaja';

  @override
  String get noCustomCategories => 'Belum ada kategori tersuai.';

  @override
  String get categorySaved => 'Kategori disimpan';

  @override
  String get defaultReadOnly => 'Kategori lalai tidak boleh diubah.';

  @override
  String get editProfile => 'Sunting profil';

  @override
  String get profileSaved => 'Profil disimpan';

  @override
  String get notSignedIn => 'Belum log masuk';

  @override
  String get err_ROOM_FULL => 'Bilik ini penuh (10 pemain).';

  @override
  String get err_ROOM_NOT_FOUND => 'Bilik tidak dijumpai.';

  @override
  String get err_NOT_HOST => 'Hanya hos boleh melakukannya.';

  @override
  String get err_NOT_ROOM_MEMBER => 'Anda tiada dalam bilik ini.';

  @override
  String get err_PLAYERS_NOT_READY => 'Bukan semua bersedia.';

  @override
  String get err_NOT_ENOUGH_PLAYERS =>
      'Sekurang-kurangnya 2 pemain diperlukan.';

  @override
  String get err_LATE_SUBMISSION => 'Terlambat — masa telah tamat.';

  @override
  String get err_ALREADY_ANSWERED => 'Anda sudah menjawab pusingan ini.';

  @override
  String get err_ROUND_CLOSED => 'Pusingan ini telah ditutup.';

  @override
  String get err_NOT_ELIGIBLE => 'Anda tidak bermain dalam pusingan ini.';

  @override
  String get err_RATE_LIMITED => 'Terlalu banyak cubaan. Tunggu sebentar.';

  @override
  String get err_DISPUTE_WINDOW_CLOSED => 'Tempoh pertikaian telah tamat.';

  @override
  String get err_TOO_MANY_DISPUTES =>
      'Anda telah membuat pertikaian maksimum pusingan ini.';

  @override
  String get err_ALREADY_DISPUTED => 'Anda sudah mempertikaikan jawapan ini.';

  @override
  String get err_DISPUTES_PENDING => 'Selesaikan pertikaian terbuka dahulu.';

  @override
  String get err_KICKED_FROM_ROOM => 'Anda telah dikeluarkan dari bilik ini.';

  @override
  String get err_NOT_AUTHENTICATED => 'Sila log masuk dahulu.';

  @override
  String get err_INVALID_DISPLAY_NAME => 'Nama paparan mesti 1–24 aksara.';
}
