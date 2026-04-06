import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/core/constants/socket_events.dart';
import 'package:mobile_app/core/network/socket_client.dart';
import 'package:mobile_app/features/notification/data/models/response/notification_item_response.dart';
import 'package:mobile_app/features/notification/data/services/notification_socket_handler.dart';

/// Real implementation of NotificationSocketHandler
class NotificationSocketHandlerImpl implements NotificationSocketHandler {
  final SocketClient _socketClient;
  final List<void Function(NotificationItemResponse)>
  _notificationPushCallbacks = [];
  final List<void Function(Map<String, dynamic>)> _notificationCountsCallbacks =
      [];
  final Map<String, List<void Function(NotificationItemResponse)>>
  _roleNotificationCallbacks = {};

  NotificationSocketHandlerImpl({required SocketClient socketClient})
    : _socketClient = socketClient {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('NotificationSocketHandler: Initializing...');
    }
    _setupListeners();
  }

  void _setupListeners() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'NotificationSocketHandler: Setting up listeners for notification_push, notification_counts, and role-specific events',
      );
    }

    // Listen to notification_push event
    _socketClient.on(SocketEvents.notificationPush, (data) {
      _notifyNotificationPush(data);
    });

    // Listen to notification_counts event
    _socketClient.on(SocketEvents.notificationCounts, (data) {
      _notifyNotificationCounts(data);
    });

    // Listen to role-specific notification events
    _socketClient.on(SocketEvents.notificationUser, (data) {
      _notifyRoleNotification(SocketEvents.notificationUser, data);
    });

    _socketClient.on(SocketEvents.notificationStore, (data) {
      _notifyRoleNotification(SocketEvents.notificationStore, data);
    });

    _socketClient.on(SocketEvents.notificationAdmin, (data) {
      _notifyRoleNotification(SocketEvents.notificationAdmin, data);
    });

    _socketClient.on(SocketEvents.notificationRider, (data) {
      _notifyRoleNotification(SocketEvents.notificationRider, data);
    });

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('NotificationSocketHandler: Listeners setup completed');
    }
  }

  void _notifyNotificationPush(dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'NotificationSocketHandler: Received notification_push with ${_notificationPushCallbacks.length} callback(s)',
      );
    }

    try {
      if (data is! Map) {
        throw FormatException(
          'notification_push expected Map, got ${data.runtimeType}',
        );
      }
      final parsedData = NotificationItemResponse.fromJson(
        Map<String, dynamic>.from(data),
      );
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'NotificationSocketHandler: Parsed notification_push to NotificationItemResponse',
        );
      }

      for (final callback in _notificationPushCallbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint(
              'NotificationSocketHandler: Error in notification_push callback: $e',
            );
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'NotificationSocketHandler: Error parsing notification_push data: $e',
        );
      }
    }
  }

  void _notifyNotificationCounts(dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'NotificationSocketHandler: Received notification_counts with ${_notificationCountsCallbacks.length} callback(s)',
      );
    }

    try {
      final parsedData = data as Map<String, dynamic>;
      for (final callback in _notificationCountsCallbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint(
              'NotificationSocketHandler: Error in notification_counts callback: $e',
            );
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'NotificationSocketHandler: Error parsing notification_counts data: $e',
        );
      }
    }
  }

  void _notifyRoleNotification(String event, dynamic data) {
    final callbacks = _roleNotificationCallbacks[event];
    if (callbacks == null || callbacks.isEmpty) return;

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'NotificationSocketHandler: Received $event with ${callbacks.length} callback(s)',
      );
    }

    try {
      if (data is! Map) {
        throw FormatException(
          '$event expected Map, got ${data.runtimeType}',
        );
      }
      final parsedData = NotificationItemResponse.fromJson(
        Map<String, dynamic>.from(data),
      );
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'NotificationSocketHandler: Parsed $event to NotificationItemResponse',
        );
      }

      for (final callback in callbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint(
              'NotificationSocketHandler: Error in $event callback: $e',
            );
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('NotificationSocketHandler: Error parsing $event data: $e');
      }
    }
  }

  String _getRoleEventName(String role) {
    switch (role.toLowerCase()) {
      case 'user':
        return SocketEvents.notificationUser;
      case 'store':
        return SocketEvents.notificationStore;
      case 'admin':
        return SocketEvents.notificationAdmin;
      case 'rider':
        return SocketEvents.notificationRider;
      default:
        return SocketEvents.notificationPush;
    }
  }

  @override
  void onNotificationPush(void Function(NotificationItemResponse) callback) {
    _notificationPushCallbacks.add(callback);
  }

  @override
  void onNotificationCounts(void Function(Map<String, dynamic>) callback) {
    _notificationCountsCallbacks.add(callback);
  }

  @override
  void removeNotificationCounts(void Function(Map<String, dynamic>) callback) {
    _notificationCountsCallbacks.remove(callback);
  }

  @override
  void onRoleNotification(
    String role,
    void Function(NotificationItemResponse) callback,
  ) {
    final eventName = _getRoleEventName(role);
    if (!_roleNotificationCallbacks.containsKey(eventName)) {
      _roleNotificationCallbacks[eventName] = [];
    }
    _roleNotificationCallbacks[eventName]!.add(callback);
  }

  @override
  void dispose() {
    _socketClient.off(SocketEvents.notificationPush);
    _socketClient.off(SocketEvents.notificationCounts);
    _notificationPushCallbacks.clear();
    _notificationCountsCallbacks.clear();
    _roleNotificationCallbacks.clear();
  }
}
