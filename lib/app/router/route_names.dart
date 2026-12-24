import 'package:collabo/data/models/enums.dart';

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

  /// Temporary developer screen for polls. Debug builds only.
  static const String pollsDev = '/dev/polls';

  static const String pollCreate = '/polls/create';
  static const String pollDetail = '/polls/:pollId';
  static const String pollVote = '/polls/:pollId/vote';

  /// Create a poll, or edit one when [pollId] is given. The details travel in
  /// the url (not in "extra"), so they survive router refreshes.
  static String pollCreatePath({
    required PollTargetType targetType,
    required String targetId,
    String? pollId,
  }) {
    return Uri(
      path: pollCreate,
      queryParameters: <String, String>{
        'targetType': targetType.json,
        'targetId': targetId,
        'pollId': ?pollId,
      },
    ).toString();
  }

  static String pollDetailPath(String pollId) => '/polls/$pollId';

  static String pollVotePath(String pollId, List<String> optionIds) {
    return Uri(
      path: '/polls/$pollId/vote',
      queryParameters: <String, String>{'options': optionIds.join(',')},
    ).toString();
  }

  /// Open to people who are not signed in.
  static const Set<String> publicRoutes = <String>{welcome, signUp, login, otp};

  /// The steps after a new account is verified.
  static const Set<String> onboardingRoutes = <String>{
    username,
    profileSetup,
    notificationPermission,
  };
}
