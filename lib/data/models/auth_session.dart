import 'package:collabo/data/models/user.dart';

/// Result of a verified OTP. The token goes to token_storage.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    required this.user,
    required this.isNewUser,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      isNewUser: json['is_new_user'] as bool,
    );
  }

  final String accessToken;
  final String? refreshToken;
  final User user;
  final bool isNewUser;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'user': user.toJson(),
      'is_new_user': isNewUser,
    };
  }

  AuthSession copyWith({
    String? accessToken,
    String? refreshToken,
    User? user,
    bool? isNewUser,
  }) {
    return AuthSession(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user ?? this.user,
      isNewUser: isNewUser ?? this.isNewUser,
    );
  }
}
