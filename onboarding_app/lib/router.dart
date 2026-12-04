import 'package:go_router/go_router.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/onboarding_page.dart';
import 'services/prefs_service.dart';

final router = GoRouter(
  initialLocation: '/home',
  redirect: (context, state) {
    final loc = state.matchedLocation;

    if (!PrefsService.isOnboardingDone()) {
      return loc == '/onboarding' ? null : '/onboarding';
    }

    if (!PrefsService.isLoggedIn()) {
      return loc == '/login' ? null : '/login';
    }

    if (loc == '/login' || loc == '/onboarding') return '/home';

    return null;
  },
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
  ],
);
