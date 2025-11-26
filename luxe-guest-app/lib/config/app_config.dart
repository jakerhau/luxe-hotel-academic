import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application configuration class
class AppConfig {
  // Singleton pattern
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  /// Initialize the app configuration
  static Future<void> initialize() async {
    await dotenv.load(fileName: ".env");
  }

  /// Get the guest app URL from environment
  String get guestAppUrl =>
      dotenv.env['GUEST_APP_URL'] ?? 'http://localhost:3030';

  /// Get the environment (development/production)
  String get environment => dotenv.env['ENVIRONMENT'] ?? 'development';

  /// Check if app is in development mode
  bool get isDevelopment => environment.toLowerCase() == 'development';

  /// Get app name
  String get appName => dotenv.env['APP_NAME'] ?? 'Luxe Hotel Guest';

  /// Get app version
  String get appVersion => dotenv.env['APP_VERSION'] ?? '0.1.0';

  /// Print configuration for debugging
  void printConfig() {
    // ignore: avoid_print
    print('=== App Configuration ===');
    // ignore: avoid_print
    print('App Name: $appName');
    // ignore: avoid_print
    print('App Version: $appVersion');
    // ignore: avoid_print
    print('Environment: $environment');
    // ignore: avoid_print
    print('Guest App URL: $guestAppUrl');
    // ignore: avoid_print
    print('Is Development: $isDevelopment');
    // ignore: avoid_print
    print('========================');
  }
}
