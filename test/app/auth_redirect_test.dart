import 'package:collabo/app/router/auth_redirect.dart';
import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

String? redirect(
  AuthStatus status,
  String location, {
  OnboardingStep step = OnboardingStep.username,
  bool expired = false,
}) {
  return authRedirect(
    status: status,
    step: step,
    sessionExpired: expired,
    location: location,
  );
}

void main() {
  group('starting up', () {
    test('everything goes to the splash screen', () {
      expect(redirect(AuthStatus.unknown, AppRoutes.home), AppRoutes.splash);
      expect(redirect(AuthStatus.unknown, AppRoutes.splash), isNull);
    });
  });

  group('logged out', () {
    test('public routes are allowed', () {
      for (final route in AppRoutes.publicRoutes) {
        expect(redirect(AuthStatus.signedOut, route), isNull);
      }
    });

    test('everything else goes to Welcome', () {
      expect(redirect(AuthStatus.signedOut, AppRoutes.home), AppRoutes.welcome);
      expect(redirect(AuthStatus.signedOut, AppRoutes.splash), AppRoutes.welcome);
      expect(redirect(AuthStatus.signedOut, AppRoutes.username), AppRoutes.welcome);
    });

    test('an expired session goes to Login', () {
      expect(redirect(AuthStatus.signedOut, AppRoutes.home, expired: true), AppRoutes.login);
    });
  });

  group('finishing sign-up', () {
    test('each step only allows its own screen', () {
      expect(
        redirect(AuthStatus.onboarding, AppRoutes.otp, step: OnboardingStep.username),
        AppRoutes.username,
      );
      expect(
        redirect(AuthStatus.onboarding, AppRoutes.username, step: OnboardingStep.username),
        isNull,
      );
      expect(
        redirect(AuthStatus.onboarding, AppRoutes.username, step: OnboardingStep.profile),
        AppRoutes.profileSetup,
      );
      expect(
        redirect(AuthStatus.onboarding, AppRoutes.home, step: OnboardingStep.notifications),
        AppRoutes.notificationPermission,
      );
    });
  });

  group('signed in', () {
    test('the auth screens go to Home', () {
      expect(redirect(AuthStatus.signedIn, AppRoutes.welcome), AppRoutes.home);
      expect(redirect(AuthStatus.signedIn, AppRoutes.login), AppRoutes.home);
      expect(redirect(AuthStatus.signedIn, AppRoutes.username), AppRoutes.home);
      expect(redirect(AuthStatus.signedIn, AppRoutes.splash), AppRoutes.home);
    });

    test('the app screens are allowed', () {
      expect(redirect(AuthStatus.signedIn, AppRoutes.home), isNull);
      expect(redirect(AuthStatus.signedIn, AppRoutes.groups), isNull);
      expect(redirect(AuthStatus.signedIn, AppRoutes.wallet), isNull);
    });
  });
}
