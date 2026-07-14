import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/user_session.dart';

import 'app_route_paths.dart';

// ── Screen imports ────────────────────────────────────────────────────────
// Auth
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';

// Shell
import '../features/home/presentation/screens/main_shell_screen.dart';

// Posts
import '../features/posts/presentation/screens/create_post_screen.dart';
import '../features/posts/presentation/screens/my_posts_screen.dart';

// Lost items
import '../features/lost_items/domain/lost_item_model.dart';
import '../features/lost_items/presentation/screens/lost_item_detail_screen.dart';

// Found items
import '../features/found_items/domain/found_item_model.dart';
import '../features/found_items/presentation/screens/found_item_detail_screen.dart';

// Search
import '../features/search/presentation/screens/search_screen.dart';

// Notifications
import '../features/notifications/presentation/screens/notifications_screen.dart';

// Campus map  — uncomment when the file is created
import '../features/campus_map/presentation/screens/campus_map_screen.dart';

// Edit post   — uncomment when the file is created
import '../features/posts/presentation/screens/edit_post_screen.dart';

// Smart matching
import '../features/matching/presentation/screens/smart_match_screen.dart';

// ── AppRoutes (backwards-compat aliases) ─────────────────────────────────
// Existing screens import AppRoutes.xxx; new screens use AppRoutePaths.xxx.
class AppRoutes {
  AppRoutes._();

  // Paths
  static const String login       = AppRoutePaths.login;
  static const String register    = AppRoutePaths.register;
  static const String home        = AppRoutePaths.home;
  static const String createPost  = AppRoutePaths.createPost;
  static const String lostDetail  = AppRoutePaths.lostDetail;
  static const String foundDetail = AppRoutePaths.foundDetail;

  // Named identifiers
  static const String loginName       = AppRoutePaths.loginName;
  static const String registerName    = AppRoutePaths.registerName;
  static const String homeName        = AppRoutePaths.homeName;
  static const String createPostName  = AppRoutePaths.createPostName;
  static const String lostDetailName  = AppRoutePaths.lostDetailName;
  static const String foundDetailName = AppRoutePaths.foundDetailName;
}

// ── AuthNotifier ──────────────────────────────────────────────────────────
// Simple ChangeNotifier that GoRouter listens to via [refreshListenable].
// It automatically syncs with Supabase Auth state.

class AuthNotifier extends ChangeNotifier {
  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;

  AuthNotifier() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      _isAuthenticated = session != null;
      if (_isAuthenticated) {
        await UserSession.instance.sync();
      } else {
        UserSession.instance.clear();
      }
      notifyListeners();
    });
  }
}

// ── AppRouter ─────────────────────────────────────────────────────────────

class AppRouter {
  AppRouter._();

  static final AuthNotifier authNotifier = AuthNotifier();

  /// Public routes — no auth required.
  static const _publicRoutes = [
    AppRoutePaths.login,
    AppRoutePaths.register,
  ];

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutePaths.login,
    refreshListenable: authNotifier,
    debugLogDiagnostics: false, // set true during development

    // ── Auth redirect guard ──────────────────────────────────────────────
    redirect: (BuildContext context, GoRouterState state) {
      final isAuth     = authNotifier.isAuthenticated;
      final location   = state.matchedLocation;
      final isPublic   = _publicRoutes.contains(location);

      // Unauthenticated user trying to access a protected screen
      if (!isAuth && !isPublic) return AppRoutePaths.login;

      // Authenticated user trying to visit login / register
      if (isAuth && isPublic) return AppRoutePaths.home;

      return null; // No redirect needed
    },

    // ── Routes ────────────────────────────────────────────────────────────
    routes: [

      // ── Auth ──────────────────────────────────────────────────────────

      GoRoute(
        path: AppRoutePaths.login,
        name: AppRoutePaths.loginName,
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: AppRoutePaths.register,
        name: AppRoutePaths.registerName,
        pageBuilder: (context, state) => _slideRightPage(
          key: state.pageKey,
          child: const RegisterScreen(),
        ),
      ),

      // ── Main shell (bottom nav host) ──────────────────────────────────

      GoRoute(
        path: AppRoutePaths.home,
        name: AppRoutePaths.homeName,
        builder: (context, state) => const MainShellScreen(),
      ),

      // ── Create post (slides UP from bottom) ───────────────────────────

      GoRoute(
        path: AppRoutePaths.createPost,
        name: AppRoutePaths.createPostName,
        pageBuilder: (context, state) => _slideUpPage(
          key: state.pageKey,
          child: const CreatePostScreen(),
        ),
      ),

      // ── Lost item detail ──────────────────────────────────────────────

      GoRoute(
        path: AppRoutePaths.lostDetail,
        name: AppRoutePaths.lostDetailName,
        pageBuilder: (context, state) {
          final item = state.extra as LostItem;
          return _slideRightPage(
            key: state.pageKey,
            child: LostItemDetailScreen(item: item),
          );
        },
      ),

      // ── Found item detail ─────────────────────────────────────────────

      GoRoute(
        path: AppRoutePaths.foundDetail,
        name: AppRoutePaths.foundDetailName,
        pageBuilder: (context, state) {
          final item = state.extra as FoundItem;
          return _slideRightPage(
            key: state.pageKey,
            child: FoundItemDetailScreen(item: item),
          );
        },
      ),

      // ── Global search (slides DOWN from top) ──────────────────────────

      GoRoute(
        path: AppRoutePaths.search,
        name: AppRoutePaths.searchName,
        pageBuilder: (context, state) => _slideDownPage(
          key: state.pageKey,
          child: const SearchScreen(),
        ),
      ),

      // ── Notifications (slides in from right) ─────────────────────────

      GoRoute(
        path: AppRoutePaths.notifications,
        name: AppRoutePaths.notificationsName,
        pageBuilder: (context, state) => _slideRightPage(
          key: state.pageKey,
          child: const NotificationsScreen(),
        ),
      ),

      // ── My Posts (slides in from right) ──────────────────────────────

      GoRoute(
        path: AppRoutePaths.myPosts,
        name: AppRoutePaths.myPostsName,
        pageBuilder: (context, state) => _slideRightPage(
          key: state.pageKey,
          child: const MyPostsScreen(),
        ),
      ),

      // ── Edit Post (slides UP from bottom) ────────────────────────────
      GoRoute(
        path: AppRoutePaths.editPost,
        name: AppRoutePaths.editPostName,
        pageBuilder: (context, state) {
          final extra = state.extra;
          return _slideUpPage(
            key: state.pageKey,
            child: EditPostScreen(
              lostItem: extra is LostItem ? extra : null,
              foundItem: extra is FoundItem ? extra : null,
            ),
          );
        },
      ),

      // ── Campus Map (slides UP from bottom) ───────────────────────────
      GoRoute(
        path: AppRoutePaths.campusMap,
        name: AppRoutePaths.campusMapName,
        pageBuilder: (context, state) => _slideUpPage(
          key: state.pageKey,
          child: const CampusMapScreen(),
        ),
      ),

      // ── Smart Match (slides UP from bottom) ──────────────────────────
      GoRoute(
        path: AppRoutePaths.smartMatch,
        name: AppRoutePaths.smartMatchName,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final matches = extra['matches'] as List<Map<String, dynamic>>? ?? [];
          final isLookingForLostItems = extra['isLookingForLostItems'] as bool? ?? false;
          return _slideUpPage(
            key: state.pageKey,
            child: SmartMatchScreen(
              matches: matches,
              isLookingForLostItems: isLookingForLostItems,
            ),
          );
        },
      ),

      // ── Profile Settings (slides in from right) ───────────────────────
      // Uncomment once profile_settings_screen.dart is created.
      //
      // GoRoute(
      //   path: AppRoutePaths.profileSettings,
      //   name: AppRoutePaths.profileSettingsName,
      //   pageBuilder: (context, state) => _slideRightPage(
      //     key: state.pageKey,
      //     child: const ProfileSettingsScreen(),
      //   ),
      // ),
    ],

    // ── 404 fallback ──────────────────────────────────────────────────────
    errorBuilder: (context, state) => _RouteErrorScreen(
      error: state.error?.toString() ?? 'Page not found',
    ),
  );

  // ── Transition helpers ─────────────────────────────────────────────────

  /// Slide in from the right (standard forward navigation).
  static CustomTransitionPage<void> _slideRightPage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  /// Slide up from the bottom (modal / sheet-style screens).
  static CustomTransitionPage<void> _slideUpPage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// Slide down from the top (search / overlay screens).
  static CustomTransitionPage<void> _slideDownPage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: const Offset(0.0, -1.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0.0, 0.6),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

// ── 404 Error Screen ──────────────────────────────────────────────────────

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 56,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text('Page not found', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                error,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.go(AppRoutePaths.home),
                icon: const Icon(Icons.home_rounded),
                label: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}