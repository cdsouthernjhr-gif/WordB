import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden at startup'),
);

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.localeCode,
    required this.soundOn,
    required this.allowPause,
    required this.onboardingDone,
    required this.guestId,
    required this.displayName,
    required this.avatar,
  });

  final ThemeMode themeMode;

  /// null = follow the device language.
  final String? localeCode;
  final bool soundOn;
  final bool allowPause;
  final bool onboardingDone;

  /// Stable anonymous identifier for offline guest records on this device.
  final String guestId;
  final String displayName;
  final String avatar;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    bool clearLocale = false,
    bool? soundOn,
    bool? allowPause,
    bool? onboardingDone,
    String? displayName,
    String? avatar,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
    soundOn: soundOn ?? this.soundOn,
    allowPause: allowPause ?? this.allowPause,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    guestId: guestId,
    displayName: displayName ?? this.displayName,
    avatar: avatar ?? this.avatar,
  );
}

class SettingsController extends Notifier<AppSettings> {
  static const _kTheme = 'theme_mode';
  static const _kLocale = 'locale';
  static const _kSound = 'sound_on';
  static const _kPause = 'allow_pause';
  static const _kOnboarding = 'onboarding_done';
  static const _kGuest = 'guest_id';
  static const _kName = 'display_name';
  static const _kAvatar = 'avatar';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    var guestId = prefs.getString(_kGuest);
    if (guestId == null) {
      guestId = const Uuid().v4();
      prefs.setString(_kGuest, guestId);
    }
    return AppSettings(
      themeMode: ThemeMode.values.byName(prefs.getString(_kTheme) ?? ThemeMode.system.name),
      localeCode: prefs.getString(_kLocale),
      soundOn: prefs.getBool(_kSound) ?? true,
      allowPause: prefs.getBool(_kPause) ?? false,
      onboardingDone: prefs.getBool(_kOnboarding) ?? false,
      guestId: guestId,
      displayName: prefs.getString(_kName) ?? '',
      avatar: prefs.getString(_kAvatar) ?? 'fox',
    );
  }

  void setThemeMode(ThemeMode mode) {
    _prefs.setString(_kTheme, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  void setLocale(String? code) {
    if (code == null) {
      _prefs.remove(_kLocale);
      state = state.copyWith(clearLocale: true);
    } else {
      _prefs.setString(_kLocale, code);
      state = state.copyWith(localeCode: code);
    }
  }

  void setSound(bool on) {
    _prefs.setBool(_kSound, on);
    state = state.copyWith(soundOn: on);
  }

  void setAllowPause(bool on) {
    _prefs.setBool(_kPause, on);
    state = state.copyWith(allowPause: on);
  }

  void completeOnboarding() {
    _prefs.setBool(_kOnboarding, true);
    state = state.copyWith(onboardingDone: true);
  }

  void setIdentity({String? displayName, String? avatar}) {
    if (displayName != null) _prefs.setString(_kName, displayName);
    if (avatar != null) _prefs.setString(_kAvatar, avatar);
    state = state.copyWith(displayName: displayName, avatar: avatar);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Avatars are rendered from built-in emoji (no network assets needed).
const Map<String, String> avatarEmoji = {
  'fox': '🦊',
  'owl': '🦉',
  'tiger': '🐯',
  'panda': '🐼',
  'cat': '🐱',
  'dog': '🐶',
  'frog': '🐸',
  'monkey': '🐵',
  'penguin': '🐧',
  'unicorn': '🦄',
  'octopus': '🐙',
  'turtle': '🐢',
};
