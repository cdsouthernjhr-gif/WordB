import 'dart:convert';
import 'dart:math';

import '../domain/game_enums.dart';

const List<String> alphabet = [
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', //
  'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
];

/// Weighted letter configuration for one language and difficulty.
/// Loaded from `assets/config/letter_profiles.json` (generated from
/// `tool/config/letter_profiles.json`), never hard-coded in the UI.
class LetterProfile {
  const LetterProfile({required this.weights, this.disabled = const {}});

  factory LetterProfile.uniform() => LetterProfile(weights: {for (final l in alphabet) l: 1});

  factory LetterProfile.fromJson(Map<String, dynamic> json) => LetterProfile(
    weights: (json['weights'] as Map<String, dynamic>).map((k, v) => MapEntry(k.toUpperCase(), (v as num).toDouble())),
    disabled: ((json['disabled'] as List?) ?? const []).map((e) => '$e'.toUpperCase()).toSet(),
  );

  final Map<String, num> weights;
  final Set<String> disabled;

  num weightOf(String letter) => disabled.contains(letter) ? 0 : (weights[letter] ?? 0);
}

class LetterProfiles {
  LetterProfiles(this._profiles);

  factory LetterProfiles.fromJsonString(String source) {
    final data = jsonDecode(source) as Map<String, dynamic>;
    final profiles = <String, LetterProfile>{};
    for (final lang in data.entries) {
      if (lang.key.startsWith('_')) continue;
      for (final diff in (lang.value as Map<String, dynamic>).entries) {
        profiles['${lang.key}/${diff.key}'] = LetterProfile.fromJson(diff.value as Map<String, dynamic>);
      }
    }
    return LetterProfiles(profiles);
  }

  final Map<String, LetterProfile> _profiles;

  LetterProfile profileFor(GameLanguage language, Difficulty difficulty) =>
      _profiles['${language.wire}/${difficulty.wire}'] ??
      _profiles['${language.wire}/normal'] ??
      LetterProfile.uniform();
}

/// Selects starting letters with configurable weighting.
///
/// Rules, in order:
///  1. letters disabled by the profile or by the player are never drawn;
///  2. letters with weight 0 are never drawn;
///  3. if [letterCounts] is given, prefer letters with at least
///     [minAnswers] known answers, then at least one, then any enabled letter;
///  4. avoid repeating [avoid] when another candidate exists;
///  5. weighted random choice among the remaining candidates.
class LetterPicker {
  LetterPicker({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  String pick({
    required LetterProfile profile,
    String? avoid,
    Set<String> extraDisabled = const {},
    Map<String, int>? letterCounts,
    int minAnswers = 1,
  }) {
    var candidates = <String, num>{
      for (final l in alphabet)
        if (!extraDisabled.contains(l) && profile.weightOf(l) > 0) l: profile.weightOf(l),
    };
    if (candidates.isEmpty) {
      // Everything disabled: fall back to any non-player-disabled letter.
      candidates = {
        for (final l in alphabet)
          if (!extraDisabled.contains(l)) l: 1,
      };
      if (candidates.isEmpty) candidates = {for (final l in alphabet) l: 1};
    }

    if (letterCounts != null) {
      for (final threshold in {minAnswers, 1}) {
        final rich = {
          for (final e in candidates.entries)
            if ((letterCounts[e.key] ?? 0) >= threshold) e.key: e.value,
        };
        final usable = avoid == null ? rich : (Map.of(rich)..remove(avoid));
        if (usable.isNotEmpty) {
          candidates = rich;
          break;
        }
      }
    }

    if (avoid != null && candidates.length > 1) {
      candidates.remove(avoid);
    }

    final total = candidates.values.fold<num>(0, (a, b) => a + b);
    var roll = _random.nextDouble() * total;
    final ordered = candidates.keys.toList()..sort();
    for (final letter in ordered) {
      roll -= candidates[letter]!;
      if (roll < 0) return letter;
    }
    return ordered.last;
  }
}
