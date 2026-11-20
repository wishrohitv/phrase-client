import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/chat/screens/chat_history_screen.dart';
import '../../features/deck/screens/deck_screen.dart';
import '../../features/discover/screens/discover_screen.dart';
import '../../features/feature/screens/feature_screen.dart';
import '../../features/movie_detail/screens/movie_detail_screen.dart';
import '../../features/plan/screens/plan_screen.dart';
import '../../features/pricing/screens/pricing_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/vocabulary/screens/vocab_detail_screen.dart';
import '../providers/app_providers.dart';
import '../shell/app_shell.dart';
import '../theme/app_colors.dart';

abstract class AppRoutes {
  static const discover = '/';
  static const movieDetail = '/movie/:imdbId';
  static const vocabDetail = '/vocab/:termId';
  static const deck = '/deck';
  static const search = '/search';
  static const pricing = '/pricing';
  static const login = '/login';
  static const register = '/register';
  static const resetPassword = '/reset-password';
  static const chatHistory = '/chat-history';
  static const profile = '/profile';
  static const feature = '/feature';
  static const plan = '/plan';

  static String movieDetailPath(
    String id, {
    String lang = 'en',
    bool byImdb = false,
  }) {
    final params = <String, String>{
      if (lang != 'en') 'lang': lang,
      if (byImdb) 'by': 'imdb',
    };
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';
    return '/movie/$id$query';
  }

  static String vocabDetailPath(String id) => '/vocab/$id';
}

// ─────────────────────────────────────────────────────────────────────────────
// Router provider — must be a Provider so GoRouter can watch authProvider
// ─────────────────────────────────────────────────────────────────────────────
final appRouterProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthListenable(ref);

  return GoRouter(
    initialLocation: AppRoutes.discover,
    debugLogDiagnostics: false,
    refreshListenable: authListenable,

    // ── Global redirect ────────────────────────────────────────────────────
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.uri.path;

      final onAuthPage =
          loc == AppRoutes.login ||
          loc == AppRoutes.register ||
          loc == AppRoutes.resetPassword;

      if (auth.status == AuthStatus.unknown) return null;
      if (!auth.isAuthenticated && !onAuthPage) return AppRoutes.login;
      if (auth.isAuthenticated && onAuthPage) return AppRoutes.discover;
      return null;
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
      GoRoute(
        path: AppRoutes.resetPassword,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ResetPasswordScreen()),
      ),

      // ── App shell (persistent nav bar) ──────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.discover,
            builder: (context, state) => const DiscoverScreen(),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: AppRoutes.deck,
            builder: (context, state) => const DeckScreen(),
          ),
          GoRoute(
            path: AppRoutes.pricing,
            builder: (context, state) => const PricingScreen(),
          ),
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
        builder: (context, state) {
          final id = state.pathParameters['imdbId']!;
          final language = state.uri.queryParameters['lang'] ?? 'en';
          final byImdb = state.uri.queryParameters['by'] == 'imdb';
          return MovieDetailScreen(
            imdbId: id,
            languageCode: language,
            byImdb: byImdb,
          );
        },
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

// ─────────────────────────────────────────────────────────────────────────────
// Admin Guard Widget
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps a screen with admin role checking.
class _AdminGuard extends ConsumerWidget {
  final Widget child;
  final String requiredRole;

  const _AdminGuard({required this.child, this.requiredRole = 'admin'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    if (userAsync.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final user = userAsync.value;
    final isAdmin = user?.role.toLowerCase() == requiredRole.toLowerCase();

    if (!isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.discover);
      });
      return const Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(
          child: Text(
            'Access denied',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return child;
  }
}
