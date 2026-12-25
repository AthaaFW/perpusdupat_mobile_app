class AppConfig {
  AppConfig._();

  /// Default API base URL, configurable at build time via:
  /// flutter run --dart-define=API_URL=http://192.168.1.10:8000
  static const String defaultApiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const int maxCartItems = 5;

  static const String prefApiUrlKey = 'api_base_url';
  static const String prefCartKey = 'borrow_cart_books';
  static const String secureTokenKey = 'sanctum_token';

  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (trimmed.isEmpty) {
      return defaultApiUrl;
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }
    return trimmed;
  }
}
