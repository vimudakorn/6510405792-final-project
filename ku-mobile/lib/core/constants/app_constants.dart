/// Application-wide constants
class AppConstants {
  // Network timeouts (in seconds)
  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;
  static const int sendTimeout = 30;

  // Retry configuration
  static const int maxRetryAttempts = 3;
  static const int retryDelaySeconds = 2;

  // Token configuration
  static const int tokenRefreshBuffer =
      60; // Refresh token 60 seconds before expiry
  static const int tokenExpiryCheckInterval = 300; // Check every 5 minutes

  // Cache configuration
  static const int cacheValidDuration = 300; // 5 minutes in seconds
  static const int maxCacheSize = 50 * 1024 * 1024; // 50 MB

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image constraints
  static const int maxImageSize = 5 * 1024 * 1024; // 5 MB
  static const int thumbnailSize = 200;
  static const int avatarSize = 400;

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;

  // Order
  static const double minimumOrderAmount = 50.0; // Minimum 50 THB
  static const double deliveryFee = 30.0; // Delivery fee 30 THB
  static const double freeDeliveryThreshold =
      200.0; // Free delivery when order reaches 200 THB

  // WebSocket
  static const int websocketReconnectDelay = 3; // seconds
  static const int websocketMaxReconnectAttempts = 5;
  static const int websocketPingInterval = 30; // seconds

  // Debug
  static const bool enableDebugLogs = true;
  static const bool enableNetworkLogs = true;
}
