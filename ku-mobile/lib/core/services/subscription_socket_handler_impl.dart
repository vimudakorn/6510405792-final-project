import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/core/constants/socket_events.dart';
import 'package:mobile_app/core/network/socket_client.dart';
import 'package:mobile_app/core/services/subscription_socket_handler.dart';

/// Real implementation of SubscriptionSocketHandler
class SubscriptionSocketHandlerImpl implements SubscriptionSocketHandler {
  final SocketClient _socketClient;
  final List<Function(dynamic)> _subscribedCallbacks = [];
  final List<Function(dynamic)> _unsubscribedCallbacks = [];

  SubscriptionSocketHandlerImpl({required SocketClient socketClient})
      : _socketClient = socketClient {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('SubscriptionSocketHandler: Initializing...');
    }
    _setupListeners();
  }

  void _setupListeners() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'SubscriptionSocketHandler: Setting up listeners for subscribed, unsubscribed',
      );
    }

    // Listen to subscribed event
    _socketClient.on(SocketEvents.subscribed, (data) {
      _notifyCallbacks(_subscribedCallbacks, data);
    });

    // Listen to unsubscribed event
    _socketClient.on(SocketEvents.unsubscribed, (data) {
      _notifyCallbacks(_unsubscribedCallbacks, data);
    });

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('SubscriptionSocketHandler: Listeners setup completed');
    }
  }

  void _notifyCallbacks(List<Function(dynamic)> callbacks, dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'SubscriptionSocketHandler: Received event with ${callbacks.length} callback(s)',
      );
    }

    for (final callback in callbacks) {
      try {
        callback(data);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('SubscriptionSocketHandler: Error in callback: $e');
        }
      }
    }
  }

  @override
  void subscribeRole(String role) {
    if (!_socketClient.isConnected) {
      if (kDebugMode) {
        debugPrint(
          'SubscriptionSocketHandler: Cannot subscribe, socket not connected',
        );
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('SubscriptionSocketHandler: Subscribing to role: $role');
    }

    _socketClient.emit(SocketEvents.subscribeRole, {'role': role});
  }

  @override
  void unsubscribeRole(String role) {
    if (!_socketClient.isConnected) {
      if (kDebugMode) {
        debugPrint(
          'SubscriptionSocketHandler: Cannot unsubscribe, socket not connected',
        );
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('SubscriptionSocketHandler: Unsubscribing from role: $role');
    }

    _socketClient.emit(SocketEvents.unsubscribeRole, {'role': role});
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
    _socketClient.off(SocketEvents.subscribed);
    _socketClient.off(SocketEvents.unsubscribed);
    _subscribedCallbacks.clear();
    _unsubscribedCallbacks.clear();
  }
}
