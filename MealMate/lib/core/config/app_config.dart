class AppConfig {
  /// Default backend URL for Android emulator is 10.0.2.2;
  /// for iOS simulator or desktop use http://localhost:8000.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static String get apiBaseUrl => '$baseUrl/api/v1';
}
