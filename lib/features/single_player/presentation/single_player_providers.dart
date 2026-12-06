import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/domain/game_enums.dart';
import '../data/session_repository.dart';
import '../domain/single_player_engine.dart';

/// Best strict-mode result on this device.
final personalBestProvider = FutureProvider<SessionSummary?>((ref) {
  ref.watch(sessionsChangedProvider);
  return ref.watch(sessionRepositoryProvider).personalBest();
});

/// Number of completed sessions waiting for upload.
final pendingSyncProvider = FutureProvider<int>((ref) {
  ref.watch(sessionsChangedProvider);
  return ref.watch(syncServiceProvider).pendingCount();
});

/// Bumped whenever a session is stored or deleted so derived views refresh.
final sessionsChangedProvider = NotifierProvider<SessionsChanged, int>(SessionsChanged.new);

class SessionsChanged extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final sessionHistoryProvider = FutureProvider.family<List<SessionSummary>, SessionFilter>((ref, filter) {
  ref.watch(sessionsChangedProvider);
  return ref.watch(sessionRepositoryProvider).history(filter: filter);
});

final singlePlayerStatsProvider = FutureProvider.family<SinglePlayerStats, SessionFilter>((ref, filter) {
  ref.watch(sessionsChangedProvider);
  return ref.watch(sessionRepositoryProvider).stats(filter: filter);
});

/// Editable choices on the setup screen. Persisted only for this app run.
class SinglePlayerSetup {
  const SinglePlayerSetup({
    this.language = GameLanguage.en,
    this.categoryMode = CategoryMode.single,
    this.categoryIds = const [],
    this.letterMode = LetterMode.fixed,
    this.durationSeconds = 60,
    this.miniRoundSeconds = 20,
    this.difficulty = Difficulty.normal,
    this.policy = ValidationPolicy.strict,
    this.disabledLetters = const {},
  });

  final GameLanguage language;
  final CategoryMode categoryMode;
  final List<String> categoryIds;
  final LetterMode letterMode;
  final int durationSeconds;
  final int miniRoundSeconds;
  final Difficulty difficulty;
  final ValidationPolicy policy;
  final Set<String> disabledLetters;

  SinglePlayerSetup copyWith({
    GameLanguage? language,
    CategoryMode? categoryMode,
    List<String>? categoryIds,
    LetterMode? letterMode,
    int? durationSeconds,
    int? miniRoundSeconds,
    Difficulty? difficulty,
    ValidationPolicy? policy,
    Set<String>? disabledLetters,
  }) => SinglePlayerSetup(
    language: language ?? this.language,
    categoryMode: categoryMode ?? this.categoryMode,
    categoryIds: categoryIds ?? this.categoryIds,
    letterMode: letterMode ?? this.letterMode,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    miniRoundSeconds: miniRoundSeconds ?? this.miniRoundSeconds,
    difficulty: difficulty ?? this.difficulty,
    policy: policy ?? this.policy,
    disabledLetters: disabledLetters ?? this.disabledLetters,
  );

  SinglePlayerConfig toConfig({required bool pauseEnabled}) => SinglePlayerConfig(
    language: language,
    categoryMode: categoryMode,
    categoryIds: categoryIds,
    letterMode: letterMode,
    duration: Duration(seconds: durationSeconds),
    miniRoundDuration: Duration(seconds: miniRoundSeconds),
    difficulty: difficulty,
    policy: policy,
    pauseEnabled: pauseEnabled,
    disabledLetters: disabledLetters,
  );
}

class SinglePlayerSetupController extends Notifier<SinglePlayerSetup> {
  @override
  SinglePlayerSetup build() => const SinglePlayerSetup();

  void update(SinglePlayerSetup Function(SinglePlayerSetup s) change) => state = change(state);

  void setCategoryMode(CategoryMode mode) {
    // Single mode keeps at most one category selected.
    final ids = mode == CategoryMode.single && state.categoryIds.length > 1
        ? [state.categoryIds.first]
        : state.categoryIds;
    state = state.copyWith(categoryMode: mode, categoryIds: ids);
  }

  void toggleCategory(String id) {
    if (state.categoryMode == CategoryMode.single) {
      state = state.copyWith(categoryIds: [id]);
      return;
    }
    final ids = [...state.categoryIds];
    ids.contains(id) ? ids.remove(id) : ids.add(id);
    state = state.copyWith(categoryIds: ids);
  }

  void setCategories(List<String> ids) => state = state.copyWith(categoryIds: ids);

  void toggleLetter(String letter) {
    final s = {...state.disabledLetters};
    s.contains(letter) ? s.remove(letter) : s.add(letter);
    state = state.copyWith(disabledLetters: s);
  }
}

final singlePlayerSetupProvider = NotifierProvider<SinglePlayerSetupController, SinglePlayerSetup>(
  SinglePlayerSetupController.new,
);
