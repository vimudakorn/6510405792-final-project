import 'dart:io';
import 'package:flutter/foundation.dart';

/// Application environment types
enum Environment { dev, staging, prod }

/// Application configuration singleton
class AppConfig {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  // Default environment
  Environment _environment = Environment.dev;

  // App metadata
  static const String appName = 'KU FOOD DELIVERY';
  static const String appVersion = '1.0.0';

  // API endpoints configuration
  static final Map<Environment, ApiEndpoints> _endpoints = {
    Environment.dev: ApiEndpoints(
      kuFoodDeliveryHttpUrl: _getPlatformSpecificUrl('localhost:8080'),
      kuFoodDeliveryWebSocketUrl: _getPlatformSpecificWebSocketUrl('localhost:8081'),
    ),
    Environment.staging: ApiEndpoints(
      kuFoodDeliveryHttpUrl: 'http://api.ku-food-delivery.com/user-service/v1',
      kuFoodDeliveryWebSocketUrl: 'wss://203.154.104.25:6106',
    ),
    Environment.prod: ApiEndpoints(
      kuFoodDeliveryHttpUrl: 'http://203.154.104.25:5056/user-service/v1',
      kuFoodDeliveryWebSocketUrl: 'wss://203.154.104.25:6106',
    ),
  };

  /// Get platform-specific URL automatically
  static String _getPlatformSpecificUrl(String url) {
    if (kIsWeb) {
      return 'http://$url';
    }

    if (Platform.isAndroid) {
      // Android emulator uses 10.0.2.2 instead of localhost
      if (url.contains('localhost')) {
        return 'http://${url.replaceAll('localhost', '10.0.2.2')}';
      }
    }

    // iOS Simulator and others use localhost
    return 'http://$url';
  }

  /// Get platform-specific WebSocket URL automatically
  /// Uses ws:// for dev and wss:// for staging/prod
  static String _getPlatformSpecificWebSocketUrl(String url) {
    if (kIsWeb) {
      return 'ws://$url';
    }

    if (Platform.isAndroid) {
      // Android emulator uses 10.0.2.2 instead of localhost
      if (url.contains('localhost')) {
        return 'ws://${url.replaceAll('localhost', '10.0.2.2')}';
      }
    }

    // iOS Simulator and others use localhost
    return 'ws://$url';
  }

  // Environment getters
  Environment get environment => _environment;
  bool get isProduction => _environment == Environment.prod;
  bool get isDevelopment => _environment == Environment.dev;
  bool get isStaging => _environment == Environment.staging;

  // API endpoint getters
  String get baseUrl => _endpoints[_environment]!.kuFoodDeliveryHttpUrl;
  String get webSocketUrl =>
      _endpoints[_environment]!.kuFoodDeliveryWebSocketUrl;

  /// Set the current environment
  void setEnvironment(Environment env) {
    _environment = env;
  }

  /// Get platform info for debugging
  String get platformInfo {
    if (kIsWeb) return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return 'Unknown';
  }

  /// Get current endpoints configuration
  ApiEndpoints get currentEndpoints => _endpoints[_environment]!;
}

/// API endpoints configuration for each environment
class ApiEndpoints {
  final String kuFoodDeliveryHttpUrl;
  final String kuFoodDeliveryWebSocketUrl;

  const ApiEndpoints({
    required this.kuFoodDeliveryHttpUrl,
    required this.kuFoodDeliveryWebSocketUrl,
  });
}
