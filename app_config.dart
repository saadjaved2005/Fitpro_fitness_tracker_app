import 'package:flutter/foundation.dart';

enum Environment { development, staging, production }

class AppConfig {
  static const Environment environment = kDebugMode
      ? Environment.development
      : Environment.production;

  static const bool enableLogging = kDebugMode;
  static const bool enablePerformanceMonitoring = kDebugMode;
  static const bool enableErrorReporting = !kDebugMode;
  static const bool enableAnalytics = !kDebugMode;

  // API Configuration
  static String get apiBaseUrl {
    switch (environment) {
      case Environment.development:
        return 'http://localhost:3000/api';
      case Environment.staging:
        return 'https://staging-api.fitpro.app';
      case Environment.production:
        return 'https://api.fitpro.app';
    }
  }

  // Feature flags
  static const bool enableAchievements = true;
  static const bool enableSocialSharing = true;
  static const bool enableOfflineMode = true;
  static const bool enablePushNotifications = true;

  // Cache configuration
  static const Duration defaultCacheDuration = Duration(hours: 1);
  static const int maxCacheSize = 100;

  // Timeout configuration
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // App versioning
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  static String getEnvironmentName() {
    switch (environment) {
      case Environment.development:
        return 'Development';
      case Environment.staging:
        return 'Staging';
      case Environment.production:
        return 'Production';
    }
  }
}