import 'package:collabo/app/gallery/component_gallery_screen.dart';
import 'package:collabo/app/router/auth_redirect.dart';
import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/app/shell/app_shell.dart';
import 'package:collabo/app/shell/coming_soon_screen.dart';
import 'package:collabo/app/theme/theme_controller.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:collabo/features/authentication/views/login_screen.dart';
import 'package:collabo/features/authentication/views/notification_permission_screen.dart';
import 'package:collabo/features/authentication/views/otp_screen.dart';
import 'package:collabo/features/authentication/views/profile_setup_screen.dart';
import 'package:collabo/features/authentication/views/sign_up_screen.dart';
import 'package:collabo/features/authentication/views/splash_screen.dart';
import 'package:collabo/features/authentication/views/username_screen.dart';
import 'package:collabo/features/authentication/views/welcome_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Builds the router. [auth] drives the route guard.
GoRouter createAppRouter({
  required AuthViewModel auth,
  required ThemeController themeController,
}) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) => authRedirect(
      status: auth.status,
      step: auth.onboardingStep,
      sessionExpired: auth.sessionExpired,
      location: state.matchedLocation,
    ),
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.signUp, builder: (context, state) => const SignUpScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.otp,
        redirect: (context, state) => auth.pendingOtp == null ? AppRoutes.welcome : null,
        builder: (context, state) {
          final pending = auth.pendingOtp;
          return pending == null ? const WelcomeScreen() : OtpScreen(args: pending);
        },
      ),
      GoRoute(path: AppRoutes.username, builder: (context, state) => const UsernameScreen()),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationPermission,
        builder: (context, state) => const NotificationPermissionScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.gallery,
          builder: (context, state) => ComponentGalleryScreen(themeMode: themeController),
        ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: <StatefulShellBranch>[
          _tab(AppRoutes.home, 'Home', Icons.home_rounded),
          _tab(AppRoutes.spaces, 'Spaces', Icons.explore_rounded),
          _tab(AppRoutes.groups, 'Groups', Icons.groups_rounded),
          _tab(AppRoutes.wallet, 'Wallet', Icons.account_balance_wallet_rounded),
          _tab(AppRoutes.profile, 'Profile', Icons.person_rounded, isProfile: true),
        ],
      ),
    ],
  );
}

/// A tab that is still a placeholder. Each one is replaced by its real
/// feature when that section is built.
StatefulShellBranch _tab(
  String path,
  String title,
  IconData icon, {
  bool isProfile = false,
}) {
  return StatefulShellBranch(
    routes: <RouteBase>[
      GoRoute(
        path: path,
        builder: (context, state) => ComingSoonScreen(
          title: title,
          icon: icon,
          isProfile: isProfile,
        ),
      ),
    ],
  );
}
