import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/network/socket_client.dart';
import 'package:mobile_app/core/providers/auth_provider.dart';
import 'package:mobile_app/core/providers/template_type_provider.dart';
import 'package:mobile_app/core/services/connection_socket_handler.dart';
import 'package:mobile_app/core/services/subscription_socket_handler.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/features/notification/data/services/notification_socket_handler.dart';
import 'package:mobile_app/features/order/data/services/order_socket_handler.dart';

part 'socket_client_provider.g.dart';

/// SocketClient provider
/// Provides access to SocketClient instance through Riverpod
final socketClientProvider = Provider<SocketClient>((ref) {
  return di.sl<SocketClient>();
});

/// Socket connection manager
/// Automatically connects/disconnects Socket.IO based on auth state
@riverpod
class SocketConnectionManager extends _$SocketConnectionManager {
  @override
  void build() {
    // Watch auth state and template type
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      _handleAuthStateChange(next);
    });

    // Watch template type changes
    ref.listen<UserTemplateType>(templateTypeProvider, (previous, next) {
      _handleTemplateTypeChange(next);
    });

    // Initial connection check
    final authState = ref.read(authControllerProvider);
    if (authState.isAuthenticated) {
      _connectSocket();
    }
  }

  void _handleAuthStateChange(AuthState authState) {
    if (authState.isAuthenticated) {
      _connectSocket();
    } else {
      _disconnectSocket();
    }
  }

  void _handleTemplateTypeChange(UserTemplateType templateType) {
    final authState = ref.read(authControllerProvider);
    if (authState.isAuthenticated) {
      // Check if mock mode is enabled
      final isMockMode = di.isMockModeEnabled();

      if (isMockMode) {
        // In mock mode, just subscribe via handler
        final subscriptionHandler = di.sl<SubscriptionSocketHandler>();
        subscriptionHandler.subscribeRole(templateType.value);
        return;
      }

      final socketClient = ref.read(socketClientProvider);
      if (socketClient.isConnected) {
        // If already connected, subscribe to new role via handler
        final subscriptionHandler = di.sl<SubscriptionSocketHandler>();
        subscriptionHandler.subscribeRole(templateType.value);
      } else {
        // If not connected, connect with new role
        _connectSocket();
      }
    }
  }

  Future<void> _connectSocket() async {
    try {
      final templateType = ref.read(templateTypeProvider);

      // Check if mock mode is enabled
      final isMockMode = di.isMockModeEnabled();

      if (isMockMode) {
        // In mock mode, just initialize handlers without connecting
        if (kDebugMode && AppConstants.enableNetworkLogs) {
          debugPrint(
            'SocketConnectionManager: Mock mode enabled, skipping real Socket.IO connection',
          );
          debugPrint(
            'SocketConnectionManager: Initializing mock socket handlers...',
          );
        }

        // Initialize handlers (will use mock implementations)
        di.sl<ConnectionSocketHandler>();
        final subscriptionHandler = di.sl<SubscriptionSocketHandler>();
        di.sl<OrderSocketHandler>();
        di.sl<NotificationSocketHandler>();

        if (kDebugMode && AppConstants.enableNetworkLogs) {
          debugPrint('SocketConnectionManager: All mock handlers initialized');
          debugPrint(
            'SocketConnectionManager: Auto-subscribing to role: ${templateType.value}',
          );
        }

        // Auto-subscribe to role in mock mode
        subscriptionHandler.subscribeRole(templateType.value);

        if (kDebugMode && AppConstants.enableNetworkLogs) {
          debugPrint('SocketConnectionManager: Mock mode setup completed');
        }
        return;
      }

      // Real mode: connect to Socket.IO
      final socketClient = ref.read(socketClientProvider);

      if (kDebugMode) {
        debugPrint(
          'SocketConnectionManager: Connecting Socket.IO with role: ${templateType.value}',
        );
      }

      await socketClient.updateAuthToken(role: templateType.value);

      // Initialize handlers after connection to ensure listeners are setup
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint('SocketConnectionManager: Initializing socket handlers...');
      }

      // Initialize handlers to setup listeners
      di.sl<ConnectionSocketHandler>();
      di.sl<SubscriptionSocketHandler>();
      di.sl<OrderSocketHandler>();
      di.sl<NotificationSocketHandler>();

      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint('SocketConnectionManager: All handlers initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SocketConnectionManager: Connection error: $e');
      }
    }
  }

  void _disconnectSocket() {
    try {
      final socketClient = ref.read(socketClientProvider);
      if (kDebugMode) {
        debugPrint('SocketConnectionManager: Disconnecting Socket.IO');
      }
      // Always tear down (in-flight connect, timers, _socket) — not only when
      // isConnected, so the next login cannot hit "Already connected" with
      // another user's handshake.
      socketClient.disconnect();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SocketConnectionManager: Disconnect error: $e');
      }
    }
  }
}
