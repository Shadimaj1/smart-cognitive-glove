import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/forms/presentation/pages/forms_example_page.dart';
import '../../features/glove_dashboard/presentation/pages/glove_dashboard_page.dart';
import '../../features/home/presentation/pages/error_showcase_page.dart';
import '../../features/home/presentation/pages/file_upload_showcase_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/language_showcase_page.dart';
import '../../features/home/presentation/pages/skeleton_showcase_page.dart';
import '../../features/home/presentation/pages/ui_showcase_page.dart';
import '../../features/live_monitor/presentation/pages/live_monitor_page.dart';
import '../../features/modules/module_catalog.dart';
import '../../features/modules/presentation/pages/planned_module_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/users/presentation/pages/user_detail_page.dart';
import '../../features/users/presentation/pages/users_page.dart';
import '../../shared/layout/app_shell.dart';
import 'app_routes.dart';

/// Kept for the starter onboarding page, which still writes it. Onboarding
/// no longer gates the app: research tools open straight to the dashboard.
final onboardingCompletedProvider = StateProvider<bool>((ref) => false);

/// Builds a page without transition animation for in-shell navigation, so
/// switching modules feels instant like a desktop app.
Page<void> _shellPage(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

GoRoute _plannedModule(String path) => GoRoute(
      path: path,
      pageBuilder: (context, state) =>
          _shellPage(state, PlannedModulePage(module: moduleCatalog[path]!)),
    );

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.dashboard),

      // Starter-template auth & onboarding (not part of the research flow).
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),

      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.matchedLocation, child: child),
        routes: [
          // ---- Main modules -------------------------------------------
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (_, state) =>
                _shellPage(state, const GloveDashboardPage()),
          ),
          _plannedModule(AppRoutes.participants),
          _plannedModule(AppRoutes.experiments),
          _plannedModule(AppRoutes.tasks),
          GoRoute(
            path: AppRoutes.liveMonitor,
            pageBuilder: (_, state) =>
                _shellPage(state, const LiveMonitorPage()),
          ),
          _plannedModule(AppRoutes.calibration),
          _plannedModule(AppRoutes.history),
          _plannedModule(AppRoutes.analytics),
          _plannedModule(AppRoutes.reports),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (_, state) => _shellPage(state, const SettingsPage()),
          ),

          // ---- Starter-template showcase (preserved, developer only) ---
          GoRoute(path: '/home', builder: (_, _) => const HomePage()),
          GoRoute(
            path: AppRoutes.starterDashboard,
            builder: (_, _) => const DashboardPage(),
          ),
          GoRoute(
            path: '/users',
            builder: (_, _) => const UsersPage(),
            routes: [
              GoRoute(
                path: ':userId',
                builder: (_, state) =>
                    UserDetailPage(userId: state.pathParameters['userId']!),
              ),
            ],
          ),
          GoRoute(
            path: '/notifications',
            builder: (_, _) => const NotificationsPage(),
          ),
          GoRoute(
              path: '/showcase/ui', builder: (_, _) => const UIShowcasePage()),
          GoRoute(
            path: '/showcase/skeletons',
            builder: (_, _) => const SkeletonShowcasePage(),
          ),
          GoRoute(
            path: '/showcase/errors',
            builder: (_, _) => const ErrorShowcasePage(),
          ),
          GoRoute(
            path: '/showcase/upload',
            builder: (_, _) => const FileUploadShowcasePage(),
          ),
          GoRoute(
            path: '/showcase/language',
            builder: (_, _) => const LanguageShowcasePage(),
          ),
          GoRoute(path: '/forms', builder: (_, _) => const FormsExamplePage()),
        ],
      ),
    ],
  );
});
