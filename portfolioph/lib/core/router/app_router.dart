import 'package:portfolioph/presentation/widgets/owned_portfolio_route.dart';
import 'package:portfolioph/presentation/widgets/owned_project_route.dart';
import 'package:portfolioph/presentation/screens/portfolio/portfolio_editor_screen.dart';
import 'package:portfolioph/presentation/screens/resume/add_edit_education_screen.dart';
import 'package:portfolioph/presentation/screens/resume/add_edit_experience_screen.dart';
// lib/core/router/app_router.dart
// ─────────────────────────────────────────────────────────────────────────────
// Application router built with GoRouter 14+.
//
// ─── Route hierarchy ──────────────────────────────────────────────────────────
//   /splash           → SplashScreen
//   /login            → LoginScreen
//   /register         → RegisterScreen
//   /dashboard        → MainScaffold (bottom-nav shell)
//     /portfolio      │
//     /resume         │  tabs are handled via NavigationProvider,
//     /skills         │  not as sub-routes, to keep IndexedStack alive.
//     /profile        │
//   ── Future routes (Sprint 2 – 8) ─────────────────────────────────────────
//   /portfolio/new         → AddPortfolioScreen
//   /portfolio/:id         → PortfolioDetailScreen
//   /project/new           → AddProjectScreen
//   /project/:id           → ProjectDetailScreen
//   /resume/education/new  → AddEducationScreen
//   /resume/experience/new → AddExperienceScreen
//   /settings              → SettingsScreen
// ─────────────────────────────────────────────────────────────────────────────

import 'package:go_router/go_router.dart';

import 'package:portfolioph/core/constants/app_constants.dart';
import 'package:portfolioph/presentation/providers/auth_provider.dart';
import 'package:portfolioph/presentation/screens/auth/login_screen.dart';
import 'package:portfolioph/presentation/screens/auth/profile_setup_screen.dart';
import 'package:portfolioph/presentation/screens/auth/register_screen.dart';
import 'package:portfolioph/presentation/screens/portfolio/add_edit_project_screen.dart';
import 'package:portfolioph/presentation/screens/admin_dashboard_screen.dart';
import 'package:portfolioph/presentation/screens/main_scaffold.dart';
import 'package:portfolioph/presentation/screens/settings/settings_screen.dart';
import 'package:portfolioph/presentation/screens/splash/splash_screen.dart';
import 'package:portfolioph/presentation/screens/teacher_dashboard_screen.dart';

// ── Named route constants ──────────────────────────────────────────────────────
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String profileSetup = '/profile-setup';
  static const String dashboard = '/dashboard';

  // ── Reserved for future sprints ────────────────────────────────────────────
  static const String portfolioNew = '/portfolio/new';
  static const String portfolioDetail = '/portfolio/:id';
  static const String projectNew = '/project/new';
  static const String projectDetail = '/project/:id';
  static const String resumeEducationNew = '/resume/education/new';
  static const String resumeExperienceNew = '/resume/experience/new';
  static const String settings = '/settings';
  static const String adminDashboard = '/admin-dashboard';
  static const String teacherDashboard = '/teacher-dashboard';
}

// ── Router factory ─────────────────────────────────────────────────────────────
class AppRouter {
  AppRouter._();

  /// Build and return a [GoRouter] instance that reads [AuthProvider] for
  /// auth-redirect decisions.
  static GoRouter create(AuthProvider authProvider) => GoRouter(
    initialLocation: authProvider.isAuthenticated
        ? (authProvider.needsProfileSetup
              ? AppRoutes.profileSetup
              : AppRoutes.dashboard)
        : AppRoutes.splash,
    refreshListenable: authProvider,
    debugLogDiagnostics: true,

    // ── Auth redirect guard ──────────────────────────────────────────
    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final location = state.uri.path;

      final isAuthRoute =
          location == AppRoutes.login || location == AppRoutes.register;
      final isSplash = location == AppRoutes.splash;

      // Always allow splash through – it manages its own redirect after init.
      if (isSplash) {
        return null;
      }

      // Unauthenticated user hitting a protected route → login.
      if (!isAuthenticated && !isAuthRoute) {
        return AppRoutes.login;
      }

      // Authenticated user hitting an auth route → dashboard.
      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.dashboard;
      }

      return null; // No redirect needed.
    },

    // ── Routes ──────────────────────────────────────────────────────────────
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ── Profile setup (post-registration) ────────────────────────
      GoRoute(
        path: AppRoutes.profileSetup,
        name: 'profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),

      // ── Protected: dashboard shell ──────────────────────────────────────────
      GoRoute(
        path: AppRoutes.dashboard,
        name: 'dashboard',
        builder: (context, state) => const MainScaffold(),
      ),

      // ── Future sprint routes (placeholders) ───────────────────────────────
      GoRoute(
        path: AppRoutes.portfolioNew,
        name: 'portfolio-new',
        builder: (context, state) => const PortfolioEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.portfolioDetail,
        name: 'portfolio-detail',
        builder: (context, state) => OwnedPortfolioRoute(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: AppRoutes.projectNew,
        name: 'project-new',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is! Map<String, dynamic>) {
            return const MainScaffold();
          }

          final userId = authProvider.currentUser?.id;
          final portfolioId = extra['portfolioId'] as int?;
          if (userId == null || portfolioId == null) {
            return const MainScaffold();
          }

          return AddEditProjectScreen(userId: userId, portfolioId: portfolioId);
        },
      ),
      GoRoute(
        path: AppRoutes.projectDetail,
        name: 'project-detail',
        builder: (context, state) => OwnedProjectRoute(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: AppRoutes.resumeEducationNew,
        name: 'resume-education-new',
        builder: (context, state) =>
            AddEditEducationScreen(userId: authProvider.currentUser!.id!),
      ),
      GoRoute(
        path: AppRoutes.resumeExperienceNew,
        name: 'resume-experience-new',
        builder: (context, state) =>
            AddEditExperienceScreen(userId: authProvider.currentUser!.id!),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        name: 'admin-dashboard',
        builder: (context, state) {
          final user = authProvider.currentUser;
          if (user == null || user.role != AppConstants.roleAdmin) {
            return const MainScaffold();
          }
          return const AdminDashboardScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.teacherDashboard,
        name: 'teacher-dashboard',
        builder: (context, state) {
          final user = authProvider.currentUser;
          final role = user?.role;
          if (role != AppConstants.roleTeacher &&
              role != AppConstants.roleCoordinator &&
              role != AppConstants.roleAdmin) {
            return const MainScaffold();
          }
          return const TeacherDashboardScreen();
        },
      ),
    ],
  );
}
