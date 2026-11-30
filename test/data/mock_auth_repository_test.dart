import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/repositories/mock/mock_auth_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';
import 'package:collabo/data/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeTokenStorage tokens;
  late MockUserStore store;
  late MockAuthRepository repo;

  const phone = '+2348012345678';

  setUp(() {
    tokens = FakeTokenStorage();
    store = MockUserStore(InMemoryKeyValueStorage());
    repo = MockAuthRepository(
      tokenStorage: tokens,
      store: store,
      latency: Duration.zero,
      clock: () => DateTime(2026, 1, 1),
    );
  });

  Future<void> signUp(String number, String username) async {
    await repo.requestOtp(phoneNumber: number, isSignUp: true);
    await repo.verifyOtp(phoneNumber: number, code: '123456');
    await repo.setUsername(username);
  }

  Matcher validationError() {
    return throwsA(
      isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.validation),
    );
  }

  test('sign up creates an account and saves a token', () async {
    await repo.requestOtp(phoneNumber: phone, isSignUp: true);
    final session = await repo.verifyOtp(phoneNumber: phone, code: '123456');

    expect(session.isNewUser, isTrue);
    expect(session.user.phoneNumber, phone);
    expect(session.user.username, isEmpty);
    expect(tokens.token, startsWith('mock-token-'));
  });

  test('a wrong or short code is rejected', () async {
    await repo.requestOtp(phoneNumber: phone, isSignUp: true);
    await expectLater(repo.verifyOtp(phoneNumber: phone, code: '000000'), validationError());
    await expectLater(repo.verifyOtp(phoneNumber: phone, code: '123'), validationError());
    expect(tokens.token, isNull);
  });

  test('login needs an existing account', () async {
    await expectLater(
      repo.requestOtp(phoneNumber: phone, isSignUp: false),
      validationError(),
    );
  });

  test('sign up is rejected for a finished account', () async {
    await signUp(phone, 'simon_o');
    await repo.logout();

    await expectLater(
      repo.requestOtp(phoneNumber: phone, isSignUp: true),
      validationError(),
    );
    await repo.requestOtp(phoneNumber: phone, isSignUp: false);
  });

  test('restoreSession returns the user while a token exists', () async {
    await signUp(phone, 'simon_o');

    final user = await repo.restoreSession();
    expect(user, isNotNull);
    expect(user!.username, 'simon_o');
  });

  test('restoreSession is null without a token', () async {
    expect(await repo.restoreSession(), isNull);
  });

  test('restoreSession clears a token that has no account', () async {
    tokens.token = 'mock-token-orphan';
    expect(await repo.restoreSession(), isNull);
    expect(tokens.token, isNull);
  });

  test('logout ends the session', () async {
    await signUp(phone, 'simon_o');
    await repo.logout();

    expect(tokens.token, isNull);
    expect(await repo.restoreSession(), isNull);
  });

  test('usernames: reserved and taken ones are not available', () async {
    expect(await repo.isUsernameAvailable('admin'), isFalse);
    expect(await repo.isUsernameAvailable('free_name'), isTrue);

    await signUp(phone, 'alice');
    expect(await repo.isUsernameAvailable('Alice'), isFalse);
  });

  test('setUsername rejects a name another user has', () async {
    await signUp(phone, 'alice');
    await repo.logout();

    const other = '+2348099999999';
    await repo.requestOtp(phoneNumber: other, isSignUp: true);
    await repo.verifyOtp(phoneNumber: other, code: '123456');
    await expectLater(repo.setUsername('alice'), validationError());
    final user = await repo.setUsername('bob');
    expect(user.username, 'bob');
  });

  test('deleteAccount removes the account', () async {
    await signUp(phone, 'simon_o');
    await repo.deleteAccount();

    expect(await repo.restoreSession(), isNull);
    expect(await store.findByPhone(phone), isNull);
  });
}
