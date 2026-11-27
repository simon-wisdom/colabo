enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  server,
  unknown,
}

/// An error from the backend or the network. ViewModels turn it into an error state.
class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
    this.details,
  });

  const ApiException.network()
      : this(type: ApiErrorType.network, message: 'No connection');

  const ApiException.timeout()
      : this(type: ApiErrorType.timeout, message: 'Request timed out');

  const ApiException.unknown([String message = 'Unknown error'])
      : this(type: ApiErrorType.unknown, message: message);

  /// Maps an HTTP status code to an error type.
  factory ApiException.fromResponse(
    int statusCode, {
    String? message,
    Map<String, dynamic>? details,
  }) {
    final type = switch (statusCode) {
      401 => ApiErrorType.unauthorized,
      403 => ApiErrorType.forbidden,
      404 => ApiErrorType.notFound,
      400 || 409 || 422 => ApiErrorType.validation,
      >= 500 => ApiErrorType.server,
      _ => ApiErrorType.unknown,
    };
    return ApiException(
      type: type,
      message: message ?? 'Request failed ($statusCode)',
      statusCode: statusCode,
      details: details,
    );
  }

  final ApiErrorType type;
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? details;

  /// Friendly text safe to show to the user.
  String get userMessage {
    return switch (type) {
      ApiErrorType.network =>
        'No internet connection. Check your network and try again.',
      ApiErrorType.timeout => 'That took too long. Please try again.',
      ApiErrorType.unauthorized =>
        'Your session has expired. Please log in again.',
      ApiErrorType.forbidden => "You don't have permission to do that.",
      ApiErrorType.notFound => "We couldn't find that.",
      ApiErrorType.validation => message,
      ApiErrorType.server =>
        'Something went wrong on our side. Please try again.',
      ApiErrorType.unknown => 'Something went wrong. Please try again.',
    };
  }

  @override
  String toString() => 'ApiException(${type.name}, $statusCode, $message)';
}
