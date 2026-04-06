import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/core/services/subscription_socket_handler.dart';

/// Mock implementation of SubscriptionSocketHandler for testing and development
class SubscriptionSocketHandlerMock implements SubscriptionSocketHandler {
  final List<Function(dynamic)> _subscribedCallbacks = [];
  final List<Function(dynamic)> _unsubscribedCallbacks = [];
  final Set<String> _subscribedRoles = {};

  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 500);

  SubscriptionSocketHandlerMock() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('SubscriptionSocketHandlerMock: Initializing...');
    }
  }

  @override
  void subscribeRole(String role) {
    if (kDebugMode) {
      debugPrint('SubscriptionSocketHandlerMock: Subscribing to role: $role');
    }

    _subscribedRoles.add(role);

    // Simulate subscription confirmation
    Future.delayed(_delay, () {
      final response = {
        'role': role,
        'message': 'Mock: Successfully subscribed to $role',
      };

      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'SubscriptionSocketHandlerMock: Simulating subscribed event for role: $role (${_subscribedCallbacks.length} callback(s))',
        );
      }

      for (final callback in _subscribedCallbacks) {
        try {
          callback(response);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('SubscriptionSocketHandlerMock: Error in callback: $e');
          }
        }
      }
    });
  }

  @override
  void unsubscribeRole(String role) {
    if (kDebugMode) {
      debugPrint('SubscriptionSocketHandlerMock: Unsubscribing from role: $role');
    }

    _subscribedRoles.remove(role);

    // Simulate unsubscription confirmation
    Future.delayed(_delay, () {
      final response = {
        'role': role,
        'message': 'Mock: Successfully unsubscribed from $role',
      };

      for (final callback in _unsubscribedCallbacks) {
        try {
          callback(response);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('SubscriptionSocketHandlerMock: Error in callback: $e');
          }
        }
      }
    });
  }

  @override
  void onSubscribed(Function(dynamic) callback) {
    _subscribedCallbacks.add(callback);
  }

  @override
  void onUnsubscribed(Function(dynamic) callback) {
    _unsubscribedCallbacks.add(callback);
  }

  @override
  void dispose() {
    _subscribedCallbacks.clear();
    _unsubscribedCallbacks.clear();
    _subscribedRoles.clear();
  }
}
