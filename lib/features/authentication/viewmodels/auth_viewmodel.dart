import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/models/user.dart';
import 'package:collabo/data/repositories/interfaces/auth_repository.dart';
import 'package:collabo/data/services/notification_service.dart';
import 'package:flutter/foundation.dart';

/// Where the user is in the app: starting, logged out, finishing sign-up, or in.
enum AuthStatus { unknown, signedOut, onboarding, signedIn }

/// The phone number a code was sent to. Kept here (not in the route) so it
/// survives router refreshes.
class PendingOtp {
  const PendingOtp({required this.phoneNumber, required this.isSignUp});

  final String phoneNumber;
  final bool isSignUp;
}

/// The steps after a new account is verified, in order.
enum OnboardingStep { username, profile, notifications }

/// App-wide sign-in state. The router listens to it and moves the user to the
/// right screen, so screens only call methods and never navigate on their own
/// after a successful step.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required AuthRepository repository,
    required NotificationService notifications,
  })  : _repository = repository,
        _notifications = notifications;

  final AuthRepository _repository;
  final NotificationService _notifications;

  AuthStatus _status = AuthStatus.unknown;
  OnboardingStep _step = OnboardingStep.username;
  User? _user;
  bool _isBusy = false;
  String? _errorMessage;
  bool _sessionExpired = false;
  PendingOtp? _pendingOtp;

  AuthStatus get status => _status;
  OnboardingStep get onboardingStep => _step;
  User? get user => _user;
  bool get isBusy => _isBusy;

  /// Set after a code was requested, until it is verified.
  PendingOtp? get pendingOtp => _pendingOtp;

  /// Friendly text for the last failed action, or null.
  String? get errorMessage => _errorMessage;

  /// True when the server ended the session (401). Login shows a message.
  bool get sessionExpired => _sessionExpired;

  /// Reads the stored session. Called once when the app starts.
  Future<void> start() async {
    try {
      final user = await _repository.restoreSession();
      if (user == null) {
        _setSignedOut();
      } else {
        _applyUser(user);
      }
    } on Object {
      _setSignedOut();
    }
  }

  Future<bool> requestOtp({required String phoneNumber, required bool isSignUp}) {
    return _run(() async {
      await _repository.requestOtp(phoneNumber: phoneNumber, isSignUp: isSignUp);
      _pendingOtp = PendingOtp(phoneNumber: phoneNumber, isSignUp: isSignUp);
    });
  }

  Future<bool> resendOtp({required String phoneNumber}) {
    return _run(() => _repository.resendOtp(phoneNumber: phoneNumber));
  }

  /// On success the status changes and the router opens the next screen.
  Future<bool> verifyOtp({required String phoneNumber, required String code}) {
    return _run(() async {
      final session = await _repository.verifyOtp(phoneNumber: phoneNumber, code: code);
      _sessionExpired = false;
      _pendingOtp = null;
      _applyUser(session.user);
    });
  }

  Future<bool> isUsernameAvailable(String username) => _repository.isUsernameAvailable(username);

  Future<bool> setUsername(String username) {
    return _run(() async {
      final updated = await _repository.setUsername(username);
      _applyUser(updated);
    });
  }

  /// Called by Profile setup when the profile was saved.
  void onProfileCompleted(User user) {
    _user = user;
    _status = AuthStatus.onboarding;
    _step = OnboardingStep.notifications;
    notifyListeners();
  }

  /// Finishes sign-up. Asks for notification permission when [requestPermission].
  Future<void> completeOnboarding({required bool requestPermission}) async {
    _isBusy = true;
    notifyListeners();
    if (requestPermission) {
      try {
        await _notifications.requestPermission();
      } on Object {
        // The permission is optional. Carry on.
      }
    }
    _isBusy = false;
    _status = AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } on Object {
      // Even if clearing fails, leave the screens.
    }
    _setSignedOut();
  }

  /// Called by the API client on a 401: clear the session and open Login.
  Future<void> handleSessionExpired() async {
    try {
      await _repository.logout();
    } on Object {
      // Ignore.
    }
    _sessionExpired = true;
    _setSignedOut(keepExpiredFlag: true);
  }

  void clearSessionExpired() {
    if (!_sessionExpired) return;
    _sessionExpired = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _applyUser(User user) {
    _user = user;
    if (user.username.isEmpty) {
      _status = AuthStatus.onboarding;
      _step = OnboardingStep.username;
    } else if (user.displayName.isEmpty) {
      _status = AuthStatus.onboarding;
      _step = OnboardingStep.profile;
    } else {
      _status = AuthStatus.signedIn;
    }
    notifyListeners();
  }

  void _setSignedOut({bool keepExpiredFlag = false}) {
    _user = null;
    _pendingOtp = null;
    _status = AuthStatus.signedOut;
    _step = OnboardingStep.username;
    if (!keepExpiredFlag) _sessionExpired = false;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      _isBusy = false;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.userMessage;
    } on Object {
      _errorMessage = 'Something went wrong. Please try again.';
    }
    _isBusy = false;
    notifyListeners();
    return false;
  }
}
