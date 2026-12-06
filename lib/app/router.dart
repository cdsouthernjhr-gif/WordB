import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/presentation/auth_screens.dart';
import '../features/categories/presentation/category_screens.dart';
import '../features/home/presentation/home_screens.dart';
import '../features/home/presentation/splash_onboarding_screens.dart';
import '../features/multiplayer/presentation/multiplayer_screens.dart';
import '../features/multiplayer/presentation/room_screen.dart';
import '../features/single_player/presentation/single_player_game_screen.dart';
import '../features/single_player/presentation/single_player_result_screens.dart';
import '../features/single_player/presentation/single_player_setup_screen.dart';
import '../features/statistics/presentation/stats_screens.dart';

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
      GoRoute(path: '/categories', builder: (_, _) => const CategoriesScreen()),
      GoRoute(path: '/categories/new', builder: (_, _) => const CategoryEditorScreen()),
      GoRoute(
        path: '/categories/:id',
        builder: (_, s) => CategoryEditorScreen(categoryId: s.pathParameters['id']),
      ),
      GoRoute(path: '/stats', builder: (_, _) => const StatisticsScreen()),
      GoRoute(path: '/leaderboard', builder: (_, _) => const LeaderboardScreen()),
      GoRoute(path: '/history', builder: (_, _) => const GameHistoryScreen()),
      GoRoute(path: '/mp', builder: (_, _) => const MultiplayerHomeScreen()),
      GoRoute(path: '/mp/create', builder: (_, _) => const CreateRoomScreen()),
      GoRoute(
        path: '/mp/join',
        builder: (_, s) => JoinRoomScreen(initialCode: s.uri.queryParameters['code']),
      ),
      GoRoute(
        path: '/mp/room/:id',
        builder: (_, s) => RoomScreen(roomId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/mp/room/:id/settings',
        builder: (_, s) => RoomSettingsScreen(roomId: s.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
