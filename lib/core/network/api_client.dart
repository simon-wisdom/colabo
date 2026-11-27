import 'dart:async';
import 'dart:convert';

import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/core/network/token_storage.dart';
import 'package:http/http.dart' as http;

/// Called when the server answers 401. The app clears the session and opens Login.
typedef UnauthorizedCallback = Future<void> Function();

/// The one HTTP client. It holds the base URL and adds the auth token.
///
/// It contains no endpoints. Remote repositories pass the paths.
/// Responses are returned as decoded JSON (a Map, a List or null).
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStorage tokenStorage,
    http.Client? httpClient,
    this.onUnauthorized,
    this.timeout = const Duration(seconds: 20),
  })  : assert(baseUrl != '', 'baseUrl must not be empty'),
        _baseUrl = baseUrl,
        _tokens = tokenStorage,
        _http = httpClient ?? http.Client();

  final String _baseUrl;
  final TokenStorage _tokens;
  final http.Client _http;
  final UnauthorizedCallback? onUnauthorized;
  final Duration timeout;

  /// Set [handleUnauthorized] to false for calls where 401 is a normal answer
  /// (for example a wrong OTP), so the user is not logged out.
  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool handleUnauthorized = true,
  }) {
    return _send('GET', path, query: query, handleUnauthorized: handleUnauthorized);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    bool handleUnauthorized = true,
  }) {
    return _send('POST', path, body: body, handleUnauthorized: handleUnauthorized);
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    bool handleUnauthorized = true,
  }) {
    return _send('PUT', path, body: body, handleUnauthorized: handleUnauthorized);
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool handleUnauthorized = true,
  }) {
    return _send('PATCH', path, body: body, handleUnauthorized: handleUnauthorized);
  }

  Future<dynamic> delete(
    String path, {
    Object? body,
    bool handleUnauthorized = true,
  }) {
    return _send('DELETE', path, body: body, handleUnauthorized: handleUnauthorized);
  }

  /// Uploads one file as multipart form data.
  Future<dynamic> upload(
    String path, {
    required String filePath,
    String field = 'file',
    bool handleUnauthorized = true,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path, null));
    request.headers.addAll(await _headers(json: false));
    request.files.add(await http.MultipartFile.fromPath(field, filePath));
    return _execute(() => _http.send(request), handleUnauthorized);
  }

  void close() => _http.close();

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    required bool handleUnauthorized,
  }) async {
    final request = http.Request(method, _uri(path, query));
    request.headers.addAll(await _headers());
    if (body != null) {
      request.body = jsonEncode(body);
    }
    return _execute(() => _http.send(request), handleUnauthorized);
  }

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('$_baseUrl$path');
    return query == null || query.isEmpty
        ? uri
        : uri.replace(queryParameters: <String, String>{
            ...uri.queryParameters,
            ...query,
          });
  }

  Future<Map<String, String>> _headers({bool json = true}) async {
    final token = await _tokens.readAccessToken();
    return <String, String>{
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _execute(
    Future<http.StreamedResponse> Function() send,
    bool handleUnauthorized,
  ) async {
    final http.Response response;
    try {
      final streamed = await send().timeout(timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException.timeout();
    } on http.ClientException {
      throw const ApiException.network();
    }
    return _handle(response, handleUnauthorized);
  }

  Future<dynamic> _handle(http.Response response, bool handleUnauthorized) async {
    final status = response.statusCode;
    final decoded = _decode(response);
    if (status >= 200 && status < 300) {
      return decoded;
    }
    if (status == 401 && handleUnauthorized) {
      await onUnauthorized?.call();
    }
    String? message;
    Map<String, dynamic>? details;
    if (decoded is Map<String, dynamic>) {
      final m = decoded['message'];
      if (m is String) message = m;
      final d = decoded['details'];
      if (d is Map<String, dynamic>) details = d;
    }
    throw ApiException.fromResponse(status, message: message, details: details);
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }
}
