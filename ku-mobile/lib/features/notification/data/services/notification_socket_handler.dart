import 'package:mobile_app/features/notification/data/models/response/notification_item_response.dart';

/// Abstract interface for notification-related socket event handling
abstract class NotificationSocketHandler {
  /// Listen to notification push events
  /// Callback receives [NotificationItemResponse] model
  void onNotificationPush(void Function(NotificationItemResponse) callback);

  /// Listen to notification counts updates
  /// Callback receives raw data as [Map<String, dynamic>] due to custom structure
  /// Structure: {user_notification: {unread: 1}, store_notification: {unread: 0}, ...}
  void onNotificationCounts(void Function(Map<String, dynamic>) callback);

  /// Stop receiving notification counts updates for a callback registered with
  /// [onNotificationCounts].
  void removeNotificationCounts(void Function(Map<String, dynamic>) callback);

  /// Listen to role-specific notification events
  /// Callback receives [NotificationItemResponse] model
  /// [role] - The role to listen to (user/store/admin/rider)
  void onRoleNotification(
    String role,
    void Function(NotificationItemResponse) callback,
  );

  /// Remove all listeners
  void dispose();
}
