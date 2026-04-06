/// Socket.IO event constants for client and server events
class SocketEvents {
  SocketEvents._();

  // ==================== Client Events ====================
  /// Client sends hello message
  static const String hello = 'hello';

  /// Client disconnects
  static const String disconnect = 'disconnect';

  /// Client subscribes to a role
  static const String subscribeRole = 'subscribe_role';

  /// Client unsubscribes from a role
  static const String unsubscribeRole = 'unsubscribe_role';

  /// Client joins an order room
  static const String joinOrderRoom = 'join_order_room';

  /// Client leaves an order room
  static const String leaveOrderRoom = 'leave_order_room';

  /// Rider signals ready to receive job offers (join rider pool)
  static const String riderReady = 'rider_ready';

  /// Rider signals not ready (leave rider pool)
  static const String riderNotReady = 'rider_not_ready';

  // ==================== Server Events ====================
  /// Server welcomes client on connection
  static const String welcome = 'welcome';

  /// Server sends error message
  static const String error = 'error';

  /// Server confirms role subscription
  static const String subscribed = 'subscribed';

  /// Server confirms role unsubscription
  static const String unsubscribed = 'unsubscribed';

  /// Server notifies client joined a room
  static const String joinedRoom = 'joined_room';

  /// Server notifies client left a room
  static const String leftRoom = 'left_room';

  /// Server sends order tracking updates
  static const String orderTracking = 'order_tracking';

  /// Server sends order status update
  static const String orderStatusUpdate = 'order_status_update';

  /// Server pushes a notification
  static const String notificationPush = 'notification_push';

  /// Server sends notification counts
  static const String notificationCounts = 'notification_counts';

  // ==================== Role-specific Notification Events ====================
  /// Server sends notification for user role
  static const String notificationUser = 'notification_user';

  /// Server sends notification for store role
  static const String notificationStore = 'notification_store';

  /// Server sends notification for admin role
  static const String notificationAdmin = 'notification_admin';

  /// Server sends notification for rider role
  static const String notificationRider = 'notification_rider';

  /// Server sends job offer to rider (when rider is ready and subscribed to rider role)
  static const String jobOffer = 'job_offer';

  /// Server sends rider_ready error (e.g. validation failed)
  static const String riderReadyError = 'rider_ready_error';

  /// Optional: server ack after rider_ready with new tokens (access_token / refresh_token)
  static const String riderReadyAck = 'rider_ready_ack';
}
