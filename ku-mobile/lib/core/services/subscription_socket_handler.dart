/// Abstract interface for subscription-related socket event handling
abstract class SubscriptionSocketHandler {
  /// Subscribe to a role
  void subscribeRole(String role);

  /// Unsubscribe from a role
  void unsubscribeRole(String role);

  /// Listen to subscription confirmation events
  /// Callback receives data with role and message
  void onSubscribed(Function(dynamic) callback);

  /// Listen to unsubscription confirmation events
  /// Callback receives data with role and message
  void onUnsubscribed(Function(dynamic) callback);

  /// Remove all listeners
  void dispose();
}
