/// Cafind — App Router
/// =====================
/// Declarative routing with GoRouter + Riverpod auth guard.
///
/// Guard logic:
///   - Not logged in  → redirect to /login (from anywhere)
///   - Logged in      → skip /login and /onboarding, go straight to /home
///
/// The router is wrapped in a [Provider] so Riverpod manages its lifecycle.
/// A [_AuthChangeNotifier] bridges the [authStateProvider] stream to
/// GoRouter's [refreshListenable], making the router re-evaluate redirects
/// automatically whenever auth state changes (sign in, sign out).
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/detail/cafe_detail_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/map/map_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/profile/my_reviews_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/profile/saved_cafes_screen.dart';
import '../../presentation/screens/profile/search_history_screen.dart';
import '../../presentation/screens/profile/settings_screen.dart';
import '../../presentation/screens/search/search_screen.dart';
import '../../presentation/screens/shell/app_shell.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Route constants
// ─────────────────────────────────────────────────────────────────────────────

class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String map = '/map';
  static const String search = '/search';
  static const String profile = '/profile';
  static const String cafeDetail = '/cafe/:id';

  // Profile sub-routes (TC-12, TC-14, TC-15)
  static const String savedCafes = '/profile/saved';
  static const String searchHistory = '/profile/history';
  static const String myReviews = '/profile/reviews';
  static const String settings = '/profile/settings';

  static String cafeDetailPath(String id) => '/cafe/$id';
}

// ─────────────────────────────────────────────────────────────────────────────
// _AuthChangeNotifier
// ─────────────────────────────────────────────────────────────────────────────

/// Bridges Firebase's auth state stream → GoRouter's refreshListenable.
///
/// Every time [FirebaseAuth.authStateChanges] emits, this notifier calls
/// [notifyListeners()], which tells GoRouter to re-run all `redirect`
/// functions. This is what makes the routing truly reactive.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier() {
    try {
      _subscription = FirebaseAuth.instance.authStateChanges().listen(
        (_) => notifyListeners(),
        onError: (_) => notifyListeners(),
      );
    } catch (e) {
      debugPrint('_AuthChangeNotifier: Firebase not ready — $e');
    }
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Router Provider
// ─────────────────────────────────────────────────────────────────────────────

/// Provides the configured [GoRouter] instance.
///
/// Re-created when [authStateProvider] changes, so the redirect guard always
/// has the latest auth state. The [_AuthChangeNotifier] ensures GoRouter
/// refreshes its redirect logic on every auth state emission.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = _AuthChangeNotifier();

  // Clean up the notifier when the provider is disposed
  ref.onDispose(authNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    debugLogDiagnostics: false,
    refreshListenable: authNotifier,

    // ── Navigation Guard ────────────────────────────────────────────────────
    redirect: (context, state) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        final isLoggedIn = user != null;
        final destination = state.matchedLocation;

        final isOnAuthPage =
            destination == AppRoutes.login ||
            destination == AppRoutes.onboarding;

        // Not logged in → redirect to onboarding if trying to access protected screen
        if (!isLoggedIn && !isOnAuthPage) return AppRoutes.onboarding;

        // Logged in → skip login/onboarding, go to home
        if (isLoggedIn && isOnAuthPage) return AppRoutes.home;
      } catch (e) {
        // Firebase not ready yet — send to onboarding as safe default
        debugPrint('Router redirect error: $e');
        if (state.matchedLocation != AppRoutes.onboarding &&
            state.matchedLocation != AppRoutes.login) {
          return AppRoutes.onboarding;
        }
      }

      // No redirect needed
      return null;
    },

    routes: [
      // ── Auth screens (outside the nav shell) ──────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // ── Main app shell (persistent bottom navigation) ─────────────────────
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.map,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MapScreen()),
          ),
          GoRoute(
            path: AppRoutes.search,
            pageBuilder: (context, state) => NoTransitionPage(
              child: SearchScreen(
                initialQuery: state.uri.queryParameters['query'],
                initialAspects:
                    state.uri.queryParametersAll['aspect'] ?? const [],
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),

      // ── Full-screen routes (outside the shell) ────────────────────────────
      GoRoute(
        path: '/cafe/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CafeDetailScreen(cafeId: id);
        },
      ),

      // ── Profile sub-routes (TC-12, TC-14, TC-15) ─────────────────────────
      GoRoute(
        path: AppRoutes.savedCafes,
        builder: (context, state) => const SavedCafesScreen(),
      ),
      GoRoute(
        path: AppRoutes.myReviews,
        builder: (context, state) => const MyReviewsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.searchHistory,
        builder: (context, state) => const SearchHistoryScreen(),
      ),
    ],
  );
});
