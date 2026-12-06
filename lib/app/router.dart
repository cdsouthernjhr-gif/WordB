import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/presentation/auth_screens.dart';
import '../features/home/presentation/home_screens.dart';
import '../features/home/presentation/splash_onboarding_screens.dart';
import '../features/single_player/presentation/single_player_game_screen.dart';
import '../features/single_player/presentation/single_player_result_screens.dart';
import '../features/single_player/presentation/single_player_setup_screen.dart';

/// All app routes. Multiplayer routes require a signed-in user; the screens
/// themselves redirect to login when the session is missing.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/login',
        builder: (_, s) => LoginScreen(redirectTo: s.extra as String?),
      ),
      GoRoute(
        path: '/register',
        builder: (_, s) => RegisterScreen(redirectTo: s.extra as String?),
      ),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/mode', builder: (_, _) => const GameModeScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/single', builder: (_, _) => const SinglePlayerSetupScreen()),
      GoRoute(
        path: '/single/play',
        builder: (_, s) => SinglePlayerGameScreen(start: s.extra),
      ),
      GoRoute(
        path: '/single/result/:id',
        builder: (_, s) => SinglePlayerResultScreen(sessionId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/single/history', builder: (_, _) => const SinglePlayerHistoryScreen()),
      GoRoute(path: '/single/best', builder: (_, _) => const PersonalBestScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
