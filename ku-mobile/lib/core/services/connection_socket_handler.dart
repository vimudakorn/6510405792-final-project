/// Abstract interface for connection-related socket event handling
abstract class ConnectionSocketHandler {
  /// Send hello message to server
  void sendHello();

  /// Listen to welcome event on connection
  /// Callback receives data with message and profile
  void onWelcome(Function(dynamic) callback);

  /// Listen to error events
  /// Callback receives error data
  void onError(Function(dynamic) callback);

  /// Remove all listeners
  void dispose();
}
