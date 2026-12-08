abstract final class ApiConfig {
  // Override per device with --dart-define=API_BASE_URL=http://...:8000
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
}
