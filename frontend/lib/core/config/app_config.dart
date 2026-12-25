class AppConfig {
  const AppConfig._();

  /// Real backend base URL. Override at build/run time:
  /// --dart-define=API_BASE_URL=http://localhost:8000
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  /// When true, the app uses local mock data/services instead of HTTP.
  /// Set to false when a real backend is available:
  /// --dart-define=USE_MOCKS=false
  static const bool useMocks = bool.fromEnvironment(
    'USE_MOCKS',
    defaultValue: true,
  );

  static const String appName = 'My OD';
}
