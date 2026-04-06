import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../storage/secure_storage.dart';

/// Socket.IO client for real-time communication
/// Supports Socket.IO server v4 protocol
class SocketClient {
  static final SocketClient _instance = SocketClient._internal();
  factory SocketClient() => _instance;

  IO.Socket? _socket;
  final SecureStorage _secureStorage = SecureStorage();
  bool _isConnecting = false;
  bool _isDisposed = false;
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  final Map<String, List<Function>> _eventListeners = {};

  /// Incremented on [disconnect]/[dispose] so in-flight [connect] aborts after await
  /// and cannot create a socket with a token read before logout.
  int _connectionEpoch = 0;

  /// Last role used in connect(); used when reconnecting so we send the same role with fresh token.
  String? _lastRole;

  SocketClient._internal();

  /// Updates [_lastRole] when the app switches role via [subscribe_role] only (no reconnect).
  /// Ensures [updateAuthToken] and internal reconnect use the current template role.
  void syncLastRoleForReconnect(String role) {
    _lastRole = role;
  }

  /// Get the socket instance
  IO.Socket? get socket => _socket;

  /// Check if socket is connected
  bool get isConnected => _socket?.connected ?? false;

  /// Check if socket is connecting
  bool get isConnecting => _isConnecting;

  /// Connect to the socket server
  /// [role] - The user role (user/store/admin/rider) to send in auth
  /// [accessToken] - When set, used for handshake instead of reading from storage (avoids stale read after login).
  /// [forceReconnect] - When true, tears down any existing socket and ignores "Already connected".
  Future<void> connect({
    String? role,
    String? accessToken,
    bool forceReconnect = false,
  }) async {
    if (_isDisposed) {
      debugPrint('SocketClient: Cannot connect, already disposed');
      return;
    }

    if (forceReconnect) {
      if (_socket != null || _isConnecting) {
        disconnect();
      }
    } else {
      if (_socket?.connected ?? false) {
        debugPrint('SocketClient: Already connected');
        return;
      }

      if (_isConnecting) {
        debugPrint('SocketClient: Connection already in progress');
        return;
      }

      // If we have a disconnected socket (e.g. after network drop), dispose it so we create a fresh one with new token.
      if (_socket != null) {
        _socket!.clearListeners();
        _socket!.disconnect();
        _socket!.dispose();
        _socket = null;
      }
    }

    _isConnecting = true;
    if (role != null) {
      _lastRole = role;
    }

    try {
      final epochAtStart = _connectionEpoch;
      final String? token = accessToken ?? await _secureStorage.getToken();
      if (epochAtStart != _connectionEpoch) {
        if (kDebugMode) {
          debugPrint(
            'SocketClient: connect aborted (superseded by disconnect/logout)',
          );
        }
        _isConnecting = false;
        return;
      }

      final webSocketUrl = AppConfig().webSocketUrl;

      if (kDebugMode) {
        debugPrint(
          'SocketClient: Connecting to $webSocketUrl with role: ${role ?? 'none'}',
        );
      }

      // Disable library auto-reconnect so we always use _handleReconnect() which
      // calls connect() and reads fresh token from storage (avoids stale token on reconnect).
      //
      // forceNew: package socket_io_client multiplexes by host:port in a module-level [cache].
      // Without this, a new IO.io() reuses the old Manager and stale handshake auth — wrong user
      // after logout/login even when we pass a new JWT in setAuth / headers.
      _socket = IO.io(
        webSocketUrl,
        IO.OptionBuilder()
            .enableForceNew()
            .setTransports(['websocket', 'polling'])
            .enableAutoConnect()
            .setAuth({
              if (token != null) 'token': token,
              if (role != null) 'role': role,
            })
            .setExtraHeaders({
              if (token != null) 'Authorization': 'Bearer $token',
            })
            .setReconnectionAttempts(0)
            .setTimeout(20000)
            .build(),
      );

      _setupEventListeners();
      _reattachEventListeners();
      _reconnectAttempts = 0;
    } catch (e) {
      debugPrint('SocketClient: Connection error: $e');
      _isConnecting = false;
      rethrow;
    }
  }

  /// Re-attach all application-level event listeners to the current socket.
  /// Required after reconnect because we create a new socket instance and the old one's listeners are gone.
  void _reattachEventListeners() {
    if (_socket == null) return;
    for (final entry in _eventListeners.entries) {
      final event = entry.key;
      final callbacks = entry.value;
      for (final callback in callbacks) {
        void wrappedCallback(dynamic data) {
          if (kDebugMode && AppConstants.enableNetworkLogs) {
            debugPrint(
              'SocketClient: Received event "$event" with data: ${_formatDataForLog(data)}',
            );
          }
          (callback as void Function(dynamic))(data);
        }

        _socket!.on(event, wrappedCallback);
      }
    }
    if (kDebugMode &&
        AppConstants.enableNetworkLogs &&
        _eventListeners.isNotEmpty) {
      debugPrint(
        'SocketClient: Re-attached ${_eventListeners.length} event type(s) to new socket',
      );
    }
  }

  /// Setup socket event listeners
  void _setupEventListeners() {
    if (_socket == null) return;

    _socket!.onConnect((_) {
      _isConnecting = false;
      _reconnectAttempts = 0;
      if (kDebugMode) {
        debugPrint('SocketClient: Connected to server');
      }
    });

    _socket!.onDisconnect((reason) {
      _isConnecting = false;
      if (kDebugMode) {
        debugPrint('SocketClient: Disconnected from server: $reason');
      }
      _handleReconnect();
    });

    _socket!.onConnectError((error) {
      _isConnecting = false;
      if (kDebugMode) {
        debugPrint('SocketClient: Connection error: $error');
      }
      _handleReconnect();
    });

    _socket!.onError((error) {
      if (kDebugMode) {
        debugPrint('SocketClient: Socket error: $error');
      }
    });

    _socket!.onReconnect((attempt) {
      _reconnectAttempts = attempt;
      if (kDebugMode) {
        debugPrint('SocketClient: Reconnected after $attempt attempts');
      }
    });

    _socket!.onReconnectAttempt((attempt) {
      _reconnectAttempts = attempt;
      if (kDebugMode) {
        debugPrint('SocketClient: Reconnection attempt $attempt');
      }
    });

    _socket!.onReconnectError((error) {
      if (kDebugMode) {
        debugPrint('SocketClient: Reconnection error: $error');
      }
    });

    _socket!.onReconnectFailed((_) {
      if (kDebugMode) {
        debugPrint('SocketClient: Reconnection failed after max attempts');
      }
    });
  }

  /// Handle reconnection with exponential backoff
  void _handleReconnect() {
    if (_isDisposed) return;
    if ((_socket?.connected ?? false)) return;

    if (_reconnectAttempts >= AppConstants.websocketMaxReconnectAttempts) {
      if (kDebugMode) {
        debugPrint(
          'SocketClient: Max reconnection attempts reached (${AppConstants.websocketMaxReconnectAttempts})',
        );
      }
      return;
    }

    _reconnectAttempts++;
    final delay =
        AppConstants.websocketReconnectDelay *
        (1 << (_reconnectAttempts - 1)); // Exponential backoff

    if (kDebugMode) {
      debugPrint(
        'SocketClient: Scheduling reconnect in ${delay}s (attempt $_reconnectAttempts)',
      );
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: delay), () {
      if (!_isDisposed && !(_socket?.connected ?? false)) {
        connect(role: _lastRole, forceReconnect: false);
      }
    });
  }

  /// Disconnect from the socket server
  void disconnect() {
    if (kDebugMode) {
      debugPrint('SocketClient: Disconnecting from server');
    }

    _connectionEpoch++;

    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    _isConnecting = false;

    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  /// Emit an event to the server
  void emit(String event, [dynamic data]) {
    if (_socket == null || !_socket!.connected) {
      if (kDebugMode) {
        debugPrint('SocketClient: Cannot emit, socket not connected');
      }
      return;
    }

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('SocketClient: Emitting event "$event" with data: $data');
    }

    _socket!.emit(event, data);
  }

  /// Listen to an event from the server.
  /// Callbacks are stored even when socket is null so they are attached when socket is created/reconnected.
  void on(String event, Function(dynamic) callback) {
    if (!_eventListeners.containsKey(event)) {
      _eventListeners[event] = [];
    }
    _eventListeners[event]!.add(callback);

    if (_socket == null) {
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'SocketClient: Registered listener for "$event" (socket not ready, will attach when connected)',
        );
      }
      return;
    }

    void wrappedCallback(dynamic data) {
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'SocketClient: Received event "$event" with data: ${_formatDataForLog(data)}',
        );
      }
      callback(data);
    }

    _socket!.on(event, wrappedCallback);

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('SocketClient: Listening to event "$event"');
    }
  }

  /// Format data for logging (truncate if too long)
  String _formatDataForLog(dynamic data) {
    if (data == null) return 'null';
    final dataStr = data.toString();
    if (dataStr.length > 500) {
      return '${dataStr.substring(0, 500)}... (truncated)';
    }
    return dataStr;
  }

  /// Stop listening to an event
  void off(String event, [Function(dynamic)? callback]) {
    if (_socket == null) return;

    if (callback != null) {
      _socket!.off(event, callback);
      _eventListeners[event]?.remove(callback);
    } else {
      _socket!.off(event);
      _eventListeners.remove(event);
    }

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('SocketClient: Stopped listening to event "$event"');
    }
  }

  /// Remove all listeners for an event
  void removeAllListeners(String event) {
    off(event);
  }

  /// Update authentication token and reconnect if needed.
  /// Uses [_lastRole] (or [role] when provided) so the handshake sends the correct role with the new token.
  /// [accessToken] when provided is used for the new handshake (e.g. JWT just returned from login API).
  /// Always uses [forceReconnect] on [connect] so a lingering "connected" session cannot keep an old user.
  Future<void> updateAuthToken({String? role, String? accessToken}) async {
    if (role != null) {
      _lastRole = role;
    }

    if (_socket != null) {
      disconnect();
    }

    final String? token =
        accessToken ?? await _secureStorage.getToken();
    if (token != null && token.isNotEmpty) {
      await connect(
        role: _lastRole,
        accessToken: token,
        forceReconnect: true,
      );
    }
  }

  /// Waits until [isConnected] or [timeout] elapses (polling; needed after [connect] / [updateAuthToken]).
  Future<bool> waitForConnection({
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_isDisposed) return false;
      if (isConnected) return true;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return isConnected;
  }

  /// Dispose resources
  void dispose() {
    if (_isDisposed) return;

    if (kDebugMode) {
      debugPrint('SocketClient: Disposing resources');
    }

    _connectionEpoch++;
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    // Remove all listeners
    _eventListeners.clear();

    // Disconnect and dispose socket
    _socket?.clearListeners();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
