import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/ai_assistant/presentation/ai_assistant_screen.dart';
import '../features/ai_assistant/presentation/chat_test_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/tracker/presentation/home_screen.dart';
import '../features/tracker/presentation/sensor_test_screen.dart';
import 'main_shell.dart';

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(hasProfileProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final has = ref.read(hasProfileProvider);
      final loc = state.matchedLocation;

      // Tunggu pengecekan baris user_profile (FR-PROF-01).
      if (!has.hasValue) return loc == '/splash' ? null : '/splash';

      if (!has.requireValue) {
        return loc == '/onboarding' ? null : '/onboarding';
      }
      if (loc == '/splash' || loc == '/onboarding') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const _SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/ai',
              builder: (_, __) => const AiAssistantScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
              routes: [
                // Layar debugging dibuka penuh (tanpa navbar) lewat Profile.
                GoRoute(
                  path: 'diagnostic',
                  parentNavigatorKey: rootKey,
                  builder: (_, __) => const SensorTestScreen(),
                ),
                GoRoute(
                  path: 'chat-test',
                  parentNavigatorKey: rootKey,
                  builder: (_, __) => const AiInstructorTest(
                    apiKey: String.fromEnvironment('GEMINI_API_KEY'),
                  ),
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
