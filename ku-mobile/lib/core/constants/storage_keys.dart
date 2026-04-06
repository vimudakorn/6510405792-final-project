/// Storage keys for SharedPreferences and SecureStorage
class StorageKeys {
  // Secure Storage Keys (for sensitive data)
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';

  // SharedPreferences Keys (for non-sensitive data)
  static const String isFirstTime = 'is_first_time';
  static const String theme = 'theme_mode';
  static const String language = 'language_code';
  static const String lastLoginEmail = 'last_login_email';

  // Cache Keys
  static const String cachedUserProfile = 'cached_user_profile';
  static const String cachedMenuItems = 'cached_menu_items';
  static const String lastCacheUpdate = 'last_cache_update_';

  // Cart Keys
  static const String cartItems = 'cart_items';
  static const String cartLastUpdate = 'cart_last_update';

  // Settings Keys
  static const String notificationsEnabled = 'notifications_enabled';
  static const String orderNotifications = 'order_notifications';
  static const String promotionNotifications = 'promotion_notifications';

  // Template Type Keys
  static const String currentTemplateType = 'current_template_type';

  /// Home browse mode: transport type string (`delivery` / `pickup`) for store menu + add to cart.
  static const String browseTransportType = 'browse_transport_type';

  /// Cached favorite store IDs (JSON array of int) for quick heart state.
  static const String favoriteStoreIds = 'favorite_store_ids';
}
