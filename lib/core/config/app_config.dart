class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String appName = 'WhileAway';
  static const String apiPrefix = '/api/v1';

  static String endpoint(String path) {
    final base = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    if (path.startsWith('/api/v1/')) return '$base$path';
    if (path == '/api/v1') return '$base$path';
    final normalized = path.startsWith('/') ? path : '/$path';
    return '$base$apiPrefix$normalized';
  }

  static bool get hasApiBaseUrl => apiBaseUrl.trim().isNotEmpty;
}
