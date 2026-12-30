enum AppEnvironment { dev, prod }

class AppConfig {
  final String apiBaseUrl;
  final AppEnvironment environment;
  final String appName;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  AppConfig({
    required this.apiBaseUrl,
    this.environment = AppEnvironment.dev,
    this.appName = 'English Learning',
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
  }) {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.hasAuthority) {
      throw ArgumentError.value(
        apiBaseUrl,
        'apiBaseUrl',
        'Must be an absolute URL.',
      );
    }
    if (environment == AppEnvironment.prod && uri.scheme != 'https') {
      throw ArgumentError.value(
        apiBaseUrl,
        'apiBaseUrl',
        'Production API URLs must use HTTPS.',
      );
    }
  }

  /// Default configuration for Android emulator accessing local Spring Boot server.
  factory AppConfig.dev({String? customBaseUrl}) {
    return AppConfig(
      apiBaseUrl: customBaseUrl ?? 'http://10.0.2.2:8080/api/v1',
      environment: AppEnvironment.dev,
    );
  }

  /// Default configuration for production environment.
  factory AppConfig.prod({required String apiBaseUrl}) {
    return AppConfig(apiBaseUrl: apiBaseUrl, environment: AppEnvironment.prod);
  }
}
