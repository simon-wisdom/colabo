import 'package:collabo/data/repositories/mock/mock_auth_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';
import 'package:collabo/data/services/notification_service.dart';
import 'package:collabo/data/services/storage_service.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeTokenStorage tokens;
  late InMemoryKeyValueStorage storage;
  late AuthViewModel vm;

  const phone = '+2348012345678';

  AuthViewModel buildVm() {
    final repo = MockAuthRepository(
      tokenStorage: tokens,
      store: MockUserStore(storage),
      latency: Duration.zero,
      clock: () => DateTime(2026, 1, 1),
    );
    return AuthViewModel(repository: repo, notifications: StubNotificationService());
  }

  setUp(() {
    tokens = FakeTokenStorage();
    storage = InMemoryKeyValueStorage();
    vm = buildVm();
  });

  tearDown(() => vm.dispose());

  test('starts logged out when there is no session', () async {
    expect(vm.status, AuthStatus.unknown);
    await vm.start();
    expect(vm.status, AuthStatus.signedOut);
  });

  test('sign up walks through every onboarding step', () async {
    await vm.start();
    expect(await vm.requestOtp(phoneNumber: phone, isSignUp: true), isTrue);
    expect(await vm.verifyOtp(phoneNumber: phone, code: '123456'), isTrue);
    expect(vm.status, AuthStatus.onboarding);
    expect(vm.onboardingStep, OnboardingStep.username);

    expect(await vm.setUsername('simon_o'), isTrue);
    expect(vm.status, AuthStatus.onboarding);
    expect(vm.onboardingStep, OnboardingStep.profile);

    vm.onProfileCompleted(vm.user!.copyWith(displayName: 'Simon'));
    expect(vm.onboardingStep, OnboardingStep.notifications);

    await vm.completeOnboarding(requestPermission: true);
    expect(vm.status, AuthStatus.signedIn);
  });

  test('a wrong code sets an error and stays logged out', () async {
    await vm.start();
    await vm.requestOtp(phoneNumber: phone, isSignUp: true);

    expect(await vm.verifyOtp(phoneNumber: phone, code: '000000'), isFalse);
    expect(vm.errorMessage, isNotNull);
    expect(vm.status, AuthStatus.signedOut);

    vm.clearError();
    expect(vm.errorMessage, isNull);
  });

  test('login with an unknown number fails with a message', () async {
    await vm.start();
    expect(await vm.requestOtp(phoneNumber: phone, isSignUp: false), isFalse);
    expect(vm.errorMessage, contains('No account'));
  });

  test('the session is restored on the next start', () async {
    await vm.start();
    await vm.requestOtp(phoneNumber: phone, isSignUp: true);
    await vm.verifyOtp(phoneNumber: phone, code: '123456');
    await vm.setUsername('simon_o');
    final repoUser = vm.user!.copyWith(displayName: 'Simon');
    // Save the finished profile the way Profile setup does.
    await MockUserStore(storage).save(repoUser);
    vm.dispose();

    vm = buildVm();
    await vm.start();
    expect(vm.status, AuthStatus.signedIn);
    expect(vm.user!.username, 'simon_o');
  });

  test('an unfinished sign-up resumes at the right step', () async {
    await vm.start();
    await vm.requestOtp(phoneNumber: phone, isSignUp: true);
    await vm.verifyOtp(phoneNumber: phone, code: '123456');
    vm.dispose();

    vm = buildVm();
    await vm.start();
    expect(vm.status, AuthStatus.onboarding);
    expect(vm.onboardingStep, OnboardingStep.username);
  });

  test('logout returns to signed out', () async {
    await vm.start();
    await vm.requestOtp(phoneNumber: phone, isSignUp: true);
    await vm.verifyOtp(phoneNumber: phone, code: '123456');
    await vm.logout();

    expect(vm.status, AuthStatus.signedOut);
    expect(vm.user, isNull);
    expect(tokens.token, isNull);
  });

  test('an expired session logs out and flags it', () async {
    await vm.start();
    await vm.requestOtp(phoneNumber: phone, isSignUp: true);
    await vm.verifyOtp(phoneNumber: phone, code: '123456');
    await vm.handleSessionExpired();

    expect(vm.status, AuthStatus.signedOut);
    expect(vm.sessionExpired, isTrue);
    vm.clearSessionExpired();
    expect(vm.sessionExpired, isFalse);
  });

  test('the code request is remembered until it is verified', () async {
    await vm.start();
    expect(vm.pendingOtp, isNull);

    await vm.requestOtp(phoneNumber: phone, isSignUp: true);
    expect(vm.pendingOtp!.phoneNumber, phone);
    expect(vm.pendingOtp!.isSignUp, isTrue);

    await vm.verifyOtp(phoneNumber: phone, code: '000000');
    expect(vm.pendingOtp, isNotNull);

    await vm.verifyOtp(phoneNumber: phone, code: '123456');
    expect(vm.pendingOtp, isNull);
  });

  test('a failed code request is not remembered', () async {
    await vm.start();
    await vm.requestOtp(phoneNumber: phone, isSignUp: false);
    expect(vm.pendingOtp, isNull);
  });
}
