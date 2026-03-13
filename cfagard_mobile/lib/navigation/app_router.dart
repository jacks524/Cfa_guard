// File: cfagard_mobile/lib/navigation/app_router.dart
import 'package:go_router/go_router.dart';

import '../ui/screens/guide_screen.dart';
import '../ui/screens/history_screen.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/result_screen.dart';
import '../ui/screens/scanner_screen.dart';
import '../ui/screens/settings_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/scanner',
      builder: (context, state) => const ScannerScreen(),
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) {
        final args = state.extra;
        if (args is! ResultScreenArgs) {
          return const HomeScreen();
        }
        return ResultScreen(args: args);
      },
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/guide',
      builder: (context, state) => const GuideScreen(),
    ),
  ],
);
