import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/core/services/connection_socket_handler.dart';

/// Mock implementation of ConnectionSocketHandler for testing and development
class ConnectionSocketHandlerMock implements ConnectionSocketHandler {
  final List<Function(dynamic)> _welcomeCallbacks = [];
  final List<Function(dynamic)> _errorCallbacks = [];

  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 500);

  ConnectionSocketHandlerMock() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('ConnectionSocketHandlerMock: Initializing...');
    }
    // Simulate welcome event on initialization
    Future.delayed(_delay, () {
      _simulateWelcome();
    });
  }

  void _simulateWelcome() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'ConnectionSocketHandlerMock: Simulating welcome event (${_welcomeCallbacks.length} callback(s))',
      );
    }

    final welcomeData = {
      'message': 'Mock: Welcome to Socket.IO',
      'profile': {'id': 'mock_user_123', 'name': 'Mock User'},
    };

    if (_welcomeCallbacks.isEmpty) {
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'ConnectionSocketHandlerMock: No welcome callbacks registered yet',
        );
      }
      return;
    }

    for (final callback in _welcomeCallbacks) {
      try {
        callback(welcomeData);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('ConnectionSocketHandlerMock: Error in callback: $e');
        }
      }
    }
  }

  @override
  void sendHello() {
    if (kDebugMode) {
      debugPrint('ConnectionSocketHandlerMock: Sending hello message');
    }
    // Note: hello_response event has been removed
  }

  @override
  void onWelcome(Function(dynamic) callback) {
    _welcomeCallbacks.add(callback);
    // If already initialized, send welcome immediately
    if (_welcomeCallbacks.length == 1) {
      Future.delayed(_delay, () {
        _simulateWelcome();
      });
    }
  }

  @override
  void onError(Function(dynamic) callback) {
    _errorCallbacks.add(callback);
  }

  @override
  void dispose() {
    _welcomeCallbacks.clear();
    _errorCallbacks.clear();
  }
}
