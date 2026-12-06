/// Supabase connection settings, injected at build time:
///
///   flutter build apk --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///                     --dart-define=SUPABASE_ANON_KEY=PUBLISHABLE_ANON_KEY
///
/// Only the public anon (publishable) key may ever be shipped in the APK.
/// The service role key is server-side only (Edge Function secrets).
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Without configuration the app still runs: single player is fully
  /// offline; online features show a "not configured" state.
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /// Defensive check: refuse to start with a service-role JWT.
  static bool looksLikeServiceRoleKey(String key) {
    final parts = key.split('.');
    if (parts.length != 3) return key.startsWith('sb_secret_');
    try {
      final normalized = parts[1].padRight((parts[1].length + 3) ~/ 4 * 4, '=');
      final payload = String.fromCharCodes(_base64UrlDecode(normalized));
      return payload.contains('"service_role"');
    } catch (_) {
      return false;
    }
  }

  static List<int> _base64UrlDecode(String input) {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
    final out = <int>[];
    var buffer = 0;
    var bits = 0;
    for (final ch in input.split('')) {
      if (ch == '=') break;
      final value = alphabet.indexOf(ch);
      if (value < 0) throw const FormatException('bad base64');
      buffer = (buffer << 6) | value;
      bits += 6;
      if (bits >= 8) {
        bits -= 8;
        out.add((buffer >> bits) & 0xFF);
      }
    }
    return out;
  }
}
