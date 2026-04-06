import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/core/constants/socket_events.dart';
import 'package:mobile_app/core/network/socket_client.dart';
import 'package:mobile_app/core/services/connection_socket_handler.dart';

/// Real implementation of ConnectionSocketHandler
class ConnectionSocketHandlerImpl implements ConnectionSocketHandler {
  final SocketClient _socketClient;
  final List<Function(dynamic)> _welcomeCallbacks = [];
  final List<Function(dynamic)> _errorCallbacks = [];

  ConnectionSocketHandlerImpl({required SocketClient socketClient})
      : _socketClient = socketClient {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('ConnectionSocketHandler: Initializing...');
    }
    _setupListeners();
  }

  void _setupListeners() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'ConnectionSocketHandler: Setting up listeners for welcome, error',
      );
    }

    // Listen to welcome event
    _socketClient.on(SocketEvents.welcome, (data) {
      _notifyCallbacks(_welcomeCallbacks, data);
    });

    // Listen to error event
    _socketClient.on(SocketEvents.error, (data) {
      _notifyCallbacks(_errorCallbacks, data);
    });

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('ConnectionSocketHandler: Listeners setup completed');
    }
  }

  void _notifyCallbacks(List<Function(dynamic)> callbacks, dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'ConnectionSocketHandler: Received event with ${callbacks.length} callback(s)',
      );
    }

    for (final callback in callbacks) {
      try {
        callback(data);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('ConnectionSocketHandler: Error in callback: $e');
        }
      }
    }
  }

  @override
  void sendHello() {
    if (!_socketClient.isConnected) {
      if (kDebugMode) {
        debugPrint(
          'ConnectionSocketHandler: Cannot send hello, socket not connected',
        );
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('ConnectionSocketHandler: Sending hello message');
    }

    _socketClient.emit(SocketEvents.hello);
  }

  @override
  void onWelcome(Function(dynamic) callback) {
    _welcomeCallbacks.add(callback);
  }

  @override
  void onError(Function(dynamic) callback) {
    _errorCallbacks.add(callback);
  }

  @override
  void dispose() {
    _socketClient.off(SocketEvents.welcome);
    _socketClient.off(SocketEvents.error);
    _welcomeCallbacks.clear();
    _errorCallbacks.clear();
  }
}
