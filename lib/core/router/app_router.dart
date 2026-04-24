import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_providers.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/listener/screens/listener_screen.dart';
import '../../features/shabad/screens/shabad_viewer_screen.dart';
import '../../features/transcription/screens/transcription_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final loggedIn = auth.isAuthenticated;
      final goingToAuth = state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';
      if (!loggedIn && !goingToAuth) return '/login';
      if (loggedIn && goingToAuth) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (_, __) => const SignupScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (_, __) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'listen',
            builder: (_, __) => const ListenerScreen(),
          ),
          GoRoute(
            path: 'transcribe',
            builder: (_, __) => const TranscriptionScreen(),
          ),
          GoRoute(
            path: 'shabad/:id',
            builder: (_, state) =>
                ShabadViewerScreen(shabadId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'settings',
            builder: (_, __) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
