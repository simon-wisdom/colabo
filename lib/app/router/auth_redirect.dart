import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';

/// The route guard. Returns where to send the user, or null to stay.
///
/// - starting: stay on Splash
/// - logged out: only the public routes (Login after an expired session)
/// - finishing sign-up: strictly the current onboarding step
/// - signed in: never the auth screens
String? authRedirect({
  required AuthStatus status,
  required OnboardingStep step,
  required bool sessionExpired,
  required String location,
}) {
  switch (status) {
    case AuthStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthStatus.signedOut:
      if (AppRoutes.publicRoutes.contains(location)) return null;
      return sessionExpired ? AppRoutes.login : AppRoutes.welcome;
    case AuthStatus.onboarding:
      final target = switch (step) {
        OnboardingStep.username => AppRoutes.username,
        OnboardingStep.profile => AppRoutes.profileSetup,
        OnboardingStep.notifications => AppRoutes.notificationPermission,
      };
      return location == target ? null : target;
    case AuthStatus.signedIn:
      final isAuthRoute = AppRoutes.publicRoutes.contains(location) ||
          AppRoutes.onboardingRoutes.contains(location) ||
          location == AppRoutes.splash;
      return isAuthRoute ? AppRoutes.home : null;
  }
}
