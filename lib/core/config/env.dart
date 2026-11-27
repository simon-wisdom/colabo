/// Build-time settings. Values come from `--dart-define`, never from secrets in code.
///
/// Mock mode (default):
///   flutter run
/// Real backend:
///   flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://example.com
abstract final class Env {
  /// True means repositories use mock data. This is the default.
  static const bool useMock = bool.fromEnvironment('USE_MOCK', defaultValue: true);

  /// Backend base URL, without a trailing slash. Empty in mock mode.
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  /// Screens that show money display a "Test mode" label when this is true.
  static bool get isTestMode => useMock;
}
