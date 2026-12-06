import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/providers.dart';
import '../../../shared/widgets/common.dart' show WordBattleException;

class Profile {
  const Profile({required this.id, required this.displayName, required this.avatar, this.username});
  final String id;
  final String displayName;
  final String avatar;
  final String? username;
}

/// Supabase Auth wrapper. Email accounts and anonymous guest accounts.
class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient? _client;

  SupabaseClient get client {
    final c = _client;
    if (c == null) throw const WordBattleException('NOT_CONFIGURED');
    return c;
  }

  static const redirectUrl = 'com.wordbattle.word_battle://login-callback';

  Future<void> signIn(String email, String password) =>
      client.auth.signInWithPassword(email: email.trim(), password: password);

  /// Returns true when the session is active immediately (no confirmation).
  Future<bool> signUp(String email, String password, String displayName) async {
    final current = client.auth.currentUser;
    if (current != null && current.isAnonymous) {
      // Upgrade the guest account in place: same user id, history is kept.
      await client.auth.updateUser(
        UserAttributes(email: email.trim(), password: password, data: {'display_name': displayName.trim()}),
        emailRedirectTo: redirectUrl,
      );
      await updateProfile(displayName: displayName);
      return false;
    }
    final res = await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'display_name': displayName.trim()},
      emailRedirectTo: redirectUrl,
    );
    return res.session != null;
  }

  /// Anonymous account so guests can join multiplayer rooms.
  Future<void> signInAsGuest(String displayName) =>
      client.auth.signInAnonymously(data: {'display_name': displayName.trim()});

  Future<void> signOut() => client.auth.signOut();

  Future<Profile?> profile() async {
    final user = client.auth.currentUser;
    if (user == null) return null;
    final row = await client
        .from('profiles')
        .select('id, display_name, avatar, username')
        .eq('id', user.id)
        .maybeSingle();
    if (row == null) return null;
    return Profile(
      id: row['id'] as String,
      displayName: row['display_name'] as String,
      avatar: row['avatar'] as String,
      username: row['username'] as String?,
    );
  }

  Future<void> updateProfile({String? displayName, String? avatar, String? preferredLanguage}) async {
    final user = client.auth.currentUser;
    if (user == null) throw const WordBattleException('NOT_AUTHENTICATED');
    await client
        .from('profiles')
        .update({'display_name': ?displayName?.trim(), 'avatar': ?avatar, 'preferred_language': ?preferredLanguage})
        .eq('id', user.id);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(supabaseClientProvider)));

final profileProvider = FutureProvider<Profile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(authRepositoryProvider).profile();
});
