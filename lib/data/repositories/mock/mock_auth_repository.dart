import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/core/network/token_storage.dart';
import 'package:collabo/data/models/auth_session.dart';
import 'package:collabo/data/models/user.dart';
import 'package:collabo/data/repositories/interfaces/auth_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';

/// Mock sign-in. Any 6-digit code works except [invalidCode], so the error
/// state can be tested. It still saves a (fake) token, so staying logged in
/// works across app restarts.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    required this.tokenStorage,
    required this.store,
    this.latency = const Duration(milliseconds: 700),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// This code is always rejected.
  static const String invalidCode = '000000';

  /// Usernames that are always taken.
  static const Set<String> takenUsernames = <String>{'admin', 'colabo', 'support', 'simon', 'ada'};

  final TokenStorage tokenStorage;
  final MockUserStore store;
  final Duration latency;
  final DateTime Function() _clock;

  Future<void> _wait() {
    return latency == Duration.zero ? Future<void>.value() : Future<void>.delayed(latency);
  }

  @override
  Future<void> requestOtp({required String phoneNumber, required bool isSignUp}) async {
    await _wait();
    final existing = await store.findByPhone(phoneNumber);
    if (isSignUp && existing != null && existing.username.isNotEmpty) {
      throw const ApiException(
        type: ApiErrorType.validation,
        message: 'An account with this number already exists. Log in instead.',
        statusCode: 422,
      );
    }
    if (!isSignUp && existing == null) {
      throw const ApiException(
        type: ApiErrorType.validation,
        message: 'No account found for this number. Sign up first.',
        statusCode: 422,
      );
    }
  }

  @override
  Future<void> resendOtp({required String phoneNumber}) => _wait();

  @override
  Future<AuthSession> verifyOtp({required String phoneNumber, required String code}) async {
    await _wait();
    if (code.length != 6 || code == invalidCode) {
      throw const ApiException(
        type: ApiErrorType.validation,
        message: 'That code is not correct. Try again.',
        statusCode: 422,
      );
    }
    final existing = await store.findByPhone(phoneNumber);
    final user = existing ??
        User(
          id: 'u_${phoneNumber.hashCode.abs()}',
          phoneNumber: phoneNumber,
          displayName: '',
          username: '',
          interests: const <String>[],
          followerCount: 0,
          followingCount: 0,
          createdAt: _clock(),
        );
    await store.save(user);
    await store.setCurrent(phoneNumber);
    final token = 'mock-token-${user.id}';
    await tokenStorage.saveTokens(accessToken: token);
    return AuthSession(
      accessToken: token,
      user: user,
      isNewUser: existing == null,
    );
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    await _wait();
    final lower = username.trim().toLowerCase();
    if (takenUsernames.contains(lower)) return false;
    final users = await store.allUsers();
    return !users.any((user) => user.username.toLowerCase() == lower);
  }

  @override
  Future<User> setUsername(String username) async {
    await _wait();
    final current = await store.currentUser();
    if (current == null) {
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        message: 'Not signed in',
        statusCode: 401,
      );
    }
    final lower = username.trim().toLowerCase();
    final users = await store.allUsers();
    final taken = takenUsernames.contains(lower) ||
        users.any((u) => u.id != current.id && u.username.toLowerCase() == lower);
    if (taken) {
      throw const ApiException(
        type: ApiErrorType.validation,
        message: 'That username is taken.',
        statusCode: 422,
      );
    }
    final updated = current.copyWith(username: username.trim());
    await store.save(updated);
    return updated;
  }

  @override
  Future<User?> restoreSession() async {
    final token = await tokenStorage.readAccessToken();
    if (token == null || token.isEmpty) return null;
    final user = await store.currentUser();
    if (user == null) {
      await tokenStorage.clear();
      return null;
    }
    return user;
  }

  @override
  Future<void> logout() async {
    await tokenStorage.clear();
    await store.setCurrent(null);
  }

  @override
  Future<void> deleteAccount() async {
    await _wait();
    final current = await store.currentUser();
    if (current != null) await store.remove(current.phoneNumber);
    await logout();
  }
}
