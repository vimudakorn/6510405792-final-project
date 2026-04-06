import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/features/notification/data/services/notification_socket_handler.dart';

import 'package:mobile_app/features/notification/data/models/response/notification_item_response.dart';

/// Mock implementation of NotificationSocketHandler for testing and development
class NotificationSocketHandlerMock implements NotificationSocketHandler {
  final List<void Function(NotificationItemResponse)>
  _notificationPushCallbacks = [];
  final List<void Function(Map<String, dynamic>)> _notificationCountsCallbacks =
      [];
  final Map<String, List<void Function(NotificationItemResponse)>>
  _roleNotificationCallbacks = {};
  Timer? _simulationTimer;
  final Map<String, Timer> _countsTimers = {};

  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 500);

  // Current mock counts (will be updated dynamically)
  int _userCount = 3;
  int _storeCount = 5;
  int _adminCount = 2;
  int _riderCount = 1;

  NotificationSocketHandlerMock() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('NotificationSocketHandlerMock: Initializing...');
    }
    _startSimulation();
  }

  void _startSimulation() {
    // Simulate periodic notification counts updates (even without callbacks for logging)
    _simulationTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _simulateNotificationCounts();
    });

    // Also simulate initial notification counts after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'NotificationSocketHandlerMock: Simulating initial notification_counts event',
        );
      }
      _simulateNotificationCounts();
    });
  }

  void _simulateNotificationCounts() {
    // Randomly update counts to simulate real-time changes
    _userCount = (_userCount + (DateTime.now().millisecond % 3)).clamp(0, 10);
    _storeCount = (_storeCount + (DateTime.now().millisecond % 2)).clamp(0, 15);
    _adminCount = (_adminCount + (DateTime.now().millisecond % 2)).clamp(0, 8);
    _riderCount = (_riderCount + (DateTime.now().millisecond % 2)).clamp(0, 5);

    final total = _userCount + _storeCount + _adminCount + _riderCount;

    // Use the same format as real server: {user_notification: {unread: 1}, ...}
    final mockCounts = {
      'user_notification': {'unread': _userCount},
      'store_notification': {'unread': _storeCount},
      'admin_notification': {'unread': _adminCount},
      'rider_notification': {'unread': _riderCount},
      'total_unread': total,
    };

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'NotificationSocketHandlerMock: Simulating notification_counts event',
      );
      debugPrint(
        'NotificationSocketHandlerMock: Sending notification_counts - user: $_userCount, store: $_storeCount, admin: $_adminCount, rider: $_riderCount, total_unread: $total (${_notificationCountsCallbacks.length} callback(s))',
      );
    }

    if (_notificationCountsCallbacks.isEmpty) {
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'NotificationSocketHandlerMock: No notification_counts callbacks registered yet',
        );
      }
      return;
    }

    Future.delayed(_delay, () {
      for (final callback in _notificationCountsCallbacks) {
        try {
          callback(mockCounts);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('NotificationSocketHandlerMock: Error in callback: $e');
          }
        }
      }
    });
  }

  NotificationItemResponse _generateMockNotification() {
    return NotificationItemResponse(
      notificationId: DateTime.now().millisecondsSinceEpoch,
      title: 'Mock Notification',
      message: 'This is a mock notification for testing',
      type: 'order',
      shrEmployeeId: 1,
      ref: 123,
      read: false,
      imageUrl: null,
      timestamp: DateTime.now().toIso8601String(),
    );
  }

  @override
  void onNotificationPush(void Function(NotificationItemResponse) callback) {
    _notificationPushCallbacks.add(callback);

    // Simulate notification push after delay
    Future.delayed(const Duration(seconds: 2), () {
      final mockNotification = _generateMockNotification();
      try {
        callback(mockNotification);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('NotificationSocketHandlerMock: Error in callback: $e');
        }
      }
    });
  }

  @override
  void onNotificationCounts(void Function(Map<String, dynamic>) callback) {
    _notificationCountsCallbacks.add(callback);

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'NotificationSocketHandlerMock: onNotificationCounts callback registered',
      );
    }

    // Simulate initial notification counts after delay
    Future.delayed(const Duration(seconds: 1), () {
      _simulateNotificationCounts();
    });

    // Create a unique timer for this callback to simulate periodic updates
    final timerId = callback.hashCode.toString();
    if (!_countsTimers.containsKey(timerId)) {
      _countsTimers[timerId] = Timer.periodic(const Duration(seconds: 5), (
        timer,
      ) {
        if (!_notificationCountsCallbacks.contains(callback)) {
          timer.cancel();
          _countsTimers.remove(timerId);
          return;
        }
        // Simulate periodic updates with changing counts
        _simulateNotificationCounts();
      });
    }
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

    // Simulate role-specific notification after delay
    Future.delayed(const Duration(seconds: 3), () {
      final mockNotification = NotificationItemResponse(
        notificationId: DateTime.now().millisecondsSinceEpoch,
        title: 'Mock $role Notification',
        message: 'This is a mock notification for $role role',
        type: role,
        shrEmployeeId: 1,
        ref: 123,
        read: false,
        imageUrl: null,
        timestamp: DateTime.now().toIso8601String(),
      );
      final callbacks = _roleNotificationCallbacks[eventName];
      if (callbacks != null) {
        for (final cb in callbacks) {
          try {
            cb(mockNotification);
          } catch (e) {
            if (kDebugMode) {
              debugPrint(
                'NotificationSocketHandlerMock: Error in callback: $e',
              );
            }
          }
        }
      }
    });
  }

  String _getRoleEventName(String role) {
    switch (role.toLowerCase()) {
      case 'user':
        return 'notification_user';
      case 'store':
        return 'notification_store';
      case 'admin':
        return 'notification_admin';
      case 'rider':
        return 'notification_rider';
      default:
        return 'notification_push';
    }
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    for (final timer in _countsTimers.values) {
      timer.cancel();
    }
    _countsTimers.clear();
    _notificationPushCallbacks.clear();
    _notificationCountsCallbacks.clear();
    _roleNotificationCallbacks.clear();
  }
}
