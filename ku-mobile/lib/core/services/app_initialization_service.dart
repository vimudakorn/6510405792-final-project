import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../config/app_config.dart';
import '../di/service_locator.dart';
import '../services/location_service.dart';
import '../utils/system_ui_helper.dart';

/// Service responsible for initializing the application
class AppInitializationService {
  static final AppInitializationService _instance =
      AppInitializationService._internal();
  factory AppInitializationService() => _instance;
  AppInitializationService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initialize the application
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      debugPrint('=== App Starting ===');

      // Set environment
      AppConfig().setEnvironment(Environment.dev);
      debugPrint('Environment set to: ${AppConfig().environment}');

      // Configure system UI
      _configureSystemUI();

      // Initialize location service (request permission)
      await _initializeLocationService();

      _isInitialized = true;
      debugPrint('App initialization completed successfully');
    } catch (e) {
      debugPrint('App initialization failed: $e');
      // Don't rethrow, allow app to continue with limited functionality
    }
  }

  /// Configure system UI based on platform
  void _configureSystemUI() {
    if (Platform.isAndroid) {
      // Use edge-to-edge approach to fix black bar issue
      SystemUIHelper.fixBlackBarWithEdgeToEdge();
    } else {
      // Use general fullscreen configuration for other platforms
      SystemUIHelper.configureSystemUIForFullscreen();
    }
  }

  /// Initialize location service and request permission
  Future<void> _initializeLocationService() async {
    try {
      final locationService = sl<LocationService>();

      // Check if location services are enabled
      final isEnabled = await locationService.isLocationServiceEnabled();
      if (!isEnabled) {
        debugPrint('Location services are disabled');
        return;
      }

      // Request location permission (non-blocking)
      final permission = await locationService.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint('Location permission denied');
        return;
      }

      debugPrint('Location service initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize location service: $e');
      // Don't rethrow, allow app to continue
    }
  }
}
