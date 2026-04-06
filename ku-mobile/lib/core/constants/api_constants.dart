/// API endpoints constants
class ApiConstants {
  // Base paths
  static const String apiVersion = '/api/v1';

  // Auth endpoints
  static const String authLogin = '$apiVersion/auth/login';
  static const String authLoginGoogle = '$apiVersion/auth/google/login';
  static const String authLogout = '$apiVersion/auth/logout';
  static const String authRefreshToken = '$apiVersion/auth/refresh';
  static const String authToken = '$apiVersion/auth/token';
  static const String authRegister = '$apiVersion/auth/register';

  // Notification endpoints
  static const String notificationList = '$apiVersion/notifications';
  static const String notificationsMarkAllRead =
      '$apiVersion/notifications/mark-all-read';
  static String notificationsMarkRead(int notificationId) =>
      '$apiVersion/notifications/mark-read/$notificationId';

  // User / profile endpoints
  static const String profileGet = '$apiVersion/profile/info';
  static const String profilePatchInfo = '$apiVersion/profile/info';
  static const String profileUploadImage = '$apiVersion/profile/upload/image';
  static const String profileDeleteImage = '$apiVersion/profile/upload/image';

  // Store endpoints
  static const String storeOwnInfo = '$apiVersion/store/info';
  static const String storesPaging = '$apiVersion/store';
  static const String storesCreate = '$apiVersion/store';
  static const String storeUpdate = '$apiVersion/store';
  static const String storeUploadImage = '$apiVersion/store/upload/image';
  static const String storeDeleteImage = '$apiVersion/store/upload/image';
  static const String storeRecommendations =
      '$apiVersion/store/recommendations';
  static const String storeCategories = '$apiVersion/category-store';
  static String storeDetail(int storeId) => '$apiVersion/store/detail/$storeId';
  static String storeVerify(int storeId) => '$apiVersion/store/$storeId/verify';

  // Favorite store (customer)
  static const String favoriteStoreList = '$apiVersion/favorite/store/list';
  static const String favoriteStorePaging = '$apiVersion/favorite/store';
  static String favoriteStoreDelete(int storeId) =>
      '$apiVersion/favorite/store/$storeId';

  // Menu endpoints
  static const String menuOwn = '$apiVersion/menu'; // GET findOwnMenu
  // backend: GET /api/v1/menu/store/:store_id = list by store, GET /api/v1/menu/detail/:menu_id = detail
  static String menu(String storeId) => '$apiVersion/menu/store/$storeId';
  static String menuDetail(int menuId) => '$apiVersion/menu/detail/$menuId';
  static const String menuCreate = '$apiVersion/menu';
  static String menuUpdate(int menuId) => '$apiVersion/menu/$menuId';
  static String menuDelete(int menuId) => menuUpdate(menuId);
  static String menuUploadImage(int menuId) =>
      '$apiVersion/menu/$menuId/upload/image';
  static String menuItem(String id) => '$apiVersion/detail/menu/$id';
  static const String menuSearch = '$apiVersion/menu/search';
  static const String menuRecommendations = '$apiVersion/menu/recommendations';
  static String menuByCategory(String category) =>
      '$apiVersion/menu/category/$category';

  // Cart endpoints
  static const String cartList = '$apiVersion/cart';
  static const String cartAddItem = '$apiVersion/cart';
  static String cartGetById(int cartId) => '$apiVersion/cart/$cartId';
  static String cartUpdate(int cartId) => '$apiVersion/cart/$cartId';
  static String cartDelete(int cartId) => '$apiVersion/cart/$cartId';
  static String cartItemUpdate(int cartItemId) =>
      '$apiVersion/cart/item/$cartItemId';
  static String cartItemDelete(int cartItemId) =>
      '$apiVersion/cart/item/$cartItemId';

  // Address endpoints
  static const String addressList = '$apiVersion/address';
  static const String addressCreate = '$apiVersion/address';
  static String addressUpdate(String addressId) =>
      '$apiVersion/address/$addressId';
  static String addressDelete(String addressId) =>
      '$apiVersion/address/$addressId';

  // Order endpoints
  static String orderCreate(String cartId) => '$apiVersion/order/cart/$cartId';
  static String order(String id) => '$apiVersion/order/$id';
  static String orderUpdateStatus(String id) => '$apiVersion/order/$id/status';
  static String orderCancelBehaviorOptions(String orderId) =>
      '$apiVersion/order/$orderId/cancel/behavior/options';
  static String orderRiderLocation(String orderId) =>
      '$apiVersion/order/$orderId/rider/location';
  static const String orderHistory = '$apiVersion/order/history';

  // Review endpoints
  static String reviewStoreOrder(String orderId) =>
      '$apiVersion/review/store/order/$orderId';
  static String reviewRiderOrder(String orderId) =>
      '$apiVersion/review/rider/order/$orderId';
  static String reviewStore(String storeId) =>
      '$apiVersion/review/store/$storeId';

  // Rider endpoints
  static const String riderRegister = '$apiVersion/rider';
  static const String riderInfo = '$apiVersion/rider/info';
  static const String riderUploadImage = '$apiVersion/rider/upload/image';
  static const String riderDeleteImage = '$apiVersion/rider/upload/image';
  static String riderVerify(int riderId) => '$apiVersion/rider/$riderId/verify';

  // Admin endpoints
  static const String adminInfo = '$apiVersion/admin/info';
  static const String adminPatchInfo = '$apiVersion/admin/info';
  static const String adminUploadImage =
      '$apiVersion/admin/profile/upload/image';
  static const String adminDeleteImage =
      '$apiVersion/admin/profile/upload/image';
  static const String adminUsers = '$apiVersion/admin/users';
  static const String adminRiders = '$apiVersion/admin/riders';
  static const String adminStores = '$apiVersion/admin/stores';
  static const String adminAdmins = '$apiVersion/admin/admins';
  static const String adminBehaviorScoreDeductions =
      '$apiVersion/admin/behavior-score-events/deductions';

  // Payment endpoints
  static const String paymentCreate = '$apiVersion/payment/create';
  static const String paymentVerify = '$apiVersion/payment/verify';
  static String paymentCallback(String orderId) =>
      '$apiVersion/payment/callback/$orderId';

  // Media: relative paths from API are loaded from GET /media/:media_path
  static const String mediaPathPrefix = '$apiVersion/media/';

  // WebSocket endpoints
  static String orderTracking(String orderId) => '/orders/$orderId/tracking';
  static String driverLocation(String driverId) => '/driver/$driverId/location';
}
