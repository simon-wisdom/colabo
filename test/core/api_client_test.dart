import 'dart:convert';

import 'package:collabo/core/network/api_client.dart';
import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/core/network/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeTokenStorage implements TokenStorage {
  _FakeTokenStorage({this.token});

  String? token;

  @override
  Future<void> clear() async => token = null;

  @override
  Future<bool> hasSession() async => token != null;

  @override
  Future<String?> readAccessToken() async => token;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    token = accessToken;
  }
}

ApiClient _client(
  MockClientHandler handler, {
  String? token,
  UnauthorizedCallback? onUnauthorized,
}) {
  return ApiClient(
    baseUrl: 'https://api.test',
    tokenStorage: _FakeTokenStorage(token: token),
    httpClient: MockClient(handler),
    onUnauthorized: onUnauthorized,
  );
}

void main() {
  test('sends the bearer token and parses JSON', () async {
    final client = _client((request) async {
      expect(request.headers['Authorization'], 'Bearer abc');
      expect(request.url.toString(), 'https://api.test/things?page=2');
      return http.Response(jsonEncode(<String, dynamic>{'ok': true}), 200);
    }, token: 'abc');

    final data = await client.get('/things', query: {'page': '2'});
    expect(data, <String, dynamic>{'ok': true});
  });

  test('401 calls onUnauthorized and throws unauthorized', () async {
    var called = false;
    final client = _client(
      (request) async => http.Response('{}', 401),
      onUnauthorized: () async => called = true,
    );

    await expectLater(
      client.get('/me'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.type,
          'type',
          ApiErrorType.unauthorized,
        ),
      ),
    );
    expect(called, isTrue);
  });

  test('401 does not log out when handleUnauthorized is false', () async {
    var called = false;
    final client = _client(
      (request) async => http.Response('{}', 401),
      onUnauthorized: () async => called = true,
    );

    await expectLater(
      client.post('/otp', handleUnauthorized: false),
      throwsA(isA<ApiException>()),
    );
    expect(called, isFalse);
  });

  test('422 uses the server message', () async {
    final client = _client(
      (request) async => http.Response('{"message":"Bad code"}', 422),
    );

    await expectLater(
      client.post('/otp', body: <String, dynamic>{'code': '1'}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.validation)
            .having((e) => e.message, 'message', 'Bad code'),
      ),
    );
  });

  test('500 maps to a server error', () async {
    final client = _client((request) async => http.Response('', 500));

    await expectLater(
      client.get('/x'),
      throwsA(
        isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.server),
      ),
    );
  });

  test('a connection failure maps to a network error', () async {
    final client = _client((request) async {
      throw http.ClientException('offline');
    });

    await expectLater(
      client.get('/x'),
      throwsA(
        isA<ApiException>().having((e) => e.type, 'type', ApiErrorType.network),
      ),
    );
  });
}
