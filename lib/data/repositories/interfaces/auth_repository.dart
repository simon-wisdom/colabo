import 'package:collabo/data/models/auth_session.dart';
import 'package:collabo/data/models/user.dart';

/// Sign up, login, session and account. Implementations save and clear the token through token_storage.
///
/// Implementations throw ApiException (section B) on failure.
abstract class AuthRepository {
  /// Sends an OTP. Sign up and login both start here.
  Future<void> requestOtp({required String phoneNumber, required bool isSignUp});

  /// Sends the OTP again.
  Future<void> resendOtp({required String phoneNumber});

  /// Verifies the code. The remote implementation stores the token.
  Future<AuthSession> verifyOtp({required String phoneNumber, required String code});

  /// Whether a username is free.
  Future<bool> isUsernameAvailable(String username);

  /// Sets the username during sign-up.
  Future<User> setUsername(String username);

  /// Used by Splash. Returns the user when a valid session exists, otherwise null.
  Future<User?> restoreSession();

  /// Clears the session.
  Future<void> logout();

  /// Deletes the account. The session ends on success.
  Future<void> deleteAccount();
}
