import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/chat/screens/chat_history_screen.dart';
import '../../features/deck/screens/deck_screen.dart';
import '../../features/discover/screens/discover_screen.dart';
import '../../features/feature/screens/feature_screen.dart';
import '../../features/movie_detail/screens/movie_detail_screen.dart';
import '../../features/plan/screens/plan_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/vocabulary/screens/vocab_detail_screen.dart';
import '../providers/app_providers.dart';
import '../shell/app_shell.dart';
import '../theme/app_colors.dart';

abstract class AppRoutes {
  static const discover = '/';
  static const movieDetail = '/movie/:movieId';
  static const vocabDetail = '/vocab/:termId';
  static const deck = '/deck';
  static const login = '/login';
  static const register = '/register';
  static const chatHistory = '/chat-history';
  static const profile = '/profile';
  static const feature = '/feature';
  static const plan = '/plan';

  static String movieDetailPath(String id) => '/movie/$id';
  static String vocabDetailPath(String id) => '/vocab/$id';
}

// ─────────────────────────────────────────────────────────────────────────────
// Route Guards
// ─────────────────────────────────────────────────────────────────────────────

/// Checks if user has admin role to allow access to admin-only routes.
/// Returns null if user is admin (allow navigation), or redirect path if not.
String? isAdminGuard(BuildContext context, WidgetRef ref) {
  final userAsync = ref.read(currentUserProvider);
  final user = userAsync.value;

  // If user is not loaded yet, allow navigation but screens will handle access
  if (userAsync.isLoading || user == null) return null;

  // Check if user has admin role
  if (user.role.toLowerCase() == 'admin') {
    return null; // Allow access
  }

  // Redirect to discover if not admin
  return AppRoutes.discover;
}

// ─────────────────────────────────────────────────────────────────────────────
// Router provider — must be a Provider so GoRouter can watch authProvider
// ─────────────────────────────────────────────────────────────────────────────
final appRouterProvider = Provider<GoRouter>((ref) {
  // Listenable that rebuilds the router when auth state changes
  final authListenable = _AuthListenable(ref);

  return GoRouter(
    initialLocation: AppRoutes.discover,
    debugLogDiagnostics: false,
    refreshListenable: authListenable,

    // ── Global redirect ────────────────────────────────────────────────────
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.uri.toString();

      final onAuthPage = loc == AppRoutes.login || loc == AppRoutes.register;

      // Still resolving stored token — show nothing (splash)
      if (auth.status == AuthStatus.unknown) return null;

      // Not logged in → send to login (unless already there)
      if (!auth.isAuthenticated && !onAuthPage) return AppRoutes.login;

      // Logged in → kick away from auth pages
      if (auth.isAuthenticated && onAuthPage) return AppRoutes.discover;

      return null; // no redirect needed
    },

    routes: [
      // ── Auth routes (no shell / nav bar) ────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: RegisterScreen()),
      ),

      // ── App shell (persistent nav bar) ──────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          // Public shell routes
          GoRoute(
            path: AppRoutes.discover,
            builder: (context, state) => const DiscoverScreen(),
          ),
          GoRoute(
            path: AppRoutes.deck,
            builder: (context, state) => const DeckScreen(),
          ),
          // Admin-only routes (wrapped with guard)
          GoRoute(
            path: AppRoutes.feature,
            builder: (context, state) => _AdminGuard(
              requiredRole: 'admin',
              child: const FeatureScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.plan,
            builder: (context, state) =>
                _AdminGuard(requiredRole: 'admin', child: const PlanScreen()),
          ),
        ],
      ),

      // ── Full-screen detail routes (no shell) ─────────────────────────────
      GoRoute(
        path: AppRoutes.movieDetail,
        builder: (context, state) =>
            MovieDetailScreen(movieId: state.pathParameters['movieId']!),
      ),
      GoRoute(
        path: AppRoutes.vocabDetail,
        builder: (context, state) =>
            VocabDetailScreen(termId: state.pathParameters['termId']!),
      ),
      GoRoute(
        path: AppRoutes.chatHistory,
        builder: (context, state) => const ChatHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});

// A ChangeNotifier that notifies GoRouter whenever authProvider changes.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen(authProvider, (prev, next) => notifyListeners());
  }
}

// Convenience getter used by widgets that don't have access to the provider
// (kept for backward-compat with direct appRouter references).
final appRouter = GoRouter(initialLocation: AppRoutes.discover, routes: []);

// ─────────────────────────────────────────────────────────────────────────────
// Admin Guard Widget
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps a screen with admin role checking.
/// If user doesn't have the required role, redirects to discover.
class _AdminGuard extends ConsumerWidget {
  final Widget child;
  final String requiredRole;

  const _AdminGuard({required this.child, this.requiredRole = 'admin'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    // If user is not loaded yet, show loading
    if (userAsync.isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final user = userAsync.value;
    final isAdmin = user?.role.toLowerCase() == requiredRole.toLowerCase();

    if (!isAdmin) {
      // Redirect to discover if not admin
      // Use WidgetsBinding to navigate after build completes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go(AppRoutes.discover);
        }
      });
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 64,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              const Text(
                'Access Denied',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This page is restricted to administrators.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.discover),
                child: const Text('Go to Discover'),
              ),
            ],
          ),
        ),
      );
    }

    return child;
  }
}
