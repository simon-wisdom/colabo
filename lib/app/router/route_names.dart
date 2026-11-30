/// Every route path in one place.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String signUp = '/sign-up';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String username = '/username';
  static const String profileSetup = '/profile-setup';
  static const String notificationPermission = '/notification-permission';

  static const String home = '/home';
  static const String spaces = '/spaces';
  static const String groups = '/groups';
  static const String wallet = '/wallet';
  static const String profile = '/profile';

  /// Temporary developer screen. Debug builds only.
  static const String gallery = '/dev/gallery';

  /// Open to people who are not signed in.
  static const Set<String> publicRoutes = <String>{welcome, signUp, login, otp};

  /// The steps after a new account is verified.
  static const Set<String> onboardingRoutes = <String>{
    username,
    profileSetup,
    notificationPermission,
  };
}
