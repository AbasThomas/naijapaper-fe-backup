/// Environment configuration for the NaijaPaper app
/// 
/// This file defines different environments (dev, staging, production)
/// and provides environment-specific configuration.

enum Environment {
  development,
  staging,
  production,
}

class EnvironmentConfig {
  final Environment environment;
  final String apiBaseUrl;
  final String wsUrl;
  final String cdnUrl;
  final bool enableLogging;
  final bool enableAnalytics;
  final bool enableCrashReporting;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  const EnvironmentConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.wsUrl,
    required this.cdnUrl,
    required this.enableLogging,
    required this.enableAnalytics,
    required this.enableCrashReporting,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  /// Development environment configuration
  factory EnvironmentConfig.development() {
    // Android emulator uses 10.0.2.2 to access host machine's localhost
    // iOS simulator and physical devices can use localhost or computer's IP
    return const EnvironmentConfig(
      environment: Environment.development,
      apiBaseUrl: 'http://10.0.2.2:3000/api/v1',  // For Android emulator
      wsUrl: 'http://10.0.2.2:3000',
      cdnUrl: 'http://10.0.2.2:3000/uploads',
      enableLogging: true,
      enableAnalytics: false,
      enableCrashReporting: false,
      connectTimeout: Duration(seconds: 30),
      receiveTimeout: Duration(seconds: 30),
    );
  }

  /// Staging environment configuration
  factory EnvironmentConfig.staging() {
    return const EnvironmentConfig(
      environment: Environment.staging,
      apiBaseUrl: 'https://staging-api.naijapaper.com/api/v1',
      wsUrl: 'https://staging-api.naijapaper.com',
      cdnUrl: 'https://staging-r2.naijapaper.com',
      enableLogging: true,
      enableAnalytics: true,
      enableCrashReporting: true,
      connectTimeout: Duration(seconds: 30),
      receiveTimeout: Duration(seconds: 30),
    );
  }

  /// Production environment configuration
  factory EnvironmentConfig.production() {
    return const EnvironmentConfig(
      environment: Environment.production,
      apiBaseUrl: 'https://api.naijapaper.com/api/v1',
      wsUrl: 'https://api.naijapaper.com',
      cdnUrl: 'https://r2.naijapaper.com',
      enableLogging: false,
      enableAnalytics: true,
      enableCrashReporting: true,
      connectTimeout: Duration(seconds: 30),
      receiveTimeout: Duration(seconds: 30),
    );
  }

  /// Get current environment configuration
  /// 
  /// This can be set via:
  /// 1. Build-time constant (--dart-define=ENVIRONMENT=production)
  /// 2. Environment variable
  /// 3. Default to development
  static EnvironmentConfig get current {
    const envString = String.fromEnvironment(
      'ENVIRONMENT',
      defaultValue: 'development',
    );

    switch (envString.toLowerCase()) {
      case 'production':
      case 'prod':
        return EnvironmentConfig.production();
      case 'staging':
      case 'stage':
        return EnvironmentConfig.staging();
      case 'development':
      case 'dev':
      default:
        return EnvironmentConfig.development();
    }
  }

  /// Check if current environment is development
  bool get isDevelopment => environment == Environment.development;

  /// Check if current environment is staging
  bool get isStaging => environment == Environment.staging;

  /// Check if current environment is production
  bool get isProduction => environment == Environment.production;

  @override
  String toString() {
    return 'EnvironmentConfig('
        'environment: $environment, '
        'apiBaseUrl: $apiBaseUrl, '
        'enableLogging: $enableLogging'
        ')';
  }
}
