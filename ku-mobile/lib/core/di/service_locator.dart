import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mobile_app/features/menu/data/datasources/menu_datasources.dart';
import 'package:mobile_app/features/menu/data/datasources/menu_mock_datasource.dart';
import 'package:mobile_app/features/menu/data/datasources/menu_remote_datasource.dart';
import 'package:mobile_app/features/menu/data/repositories/menu_repository_impl.dart';
import 'package:mobile_app/features/menu/domain/repositories/menu_repository.dart';
import 'package:mobile_app/features/admin/data/datasources/admin_datasource.dart';
import 'package:mobile_app/features/admin/data/datasources/admin_remote_datasource.dart';
import 'package:mobile_app/features/admin/data/repositories/admin_repository_impl.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/store/data/datasources/store_datasource.dart';
import 'package:mobile_app/features/store/data/datasources/store_local_datasource.dart';
import 'package:mobile_app/features/store/data/datasources/store_mock_datasource.dart';
import 'package:mobile_app/features/store/data/datasources/store_remote_datasource.dart';
import 'package:mobile_app/features/store/data/repositories/store_repository_impl.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/features/favorite_store/data/datasources/favorite_store_datasource.dart';
import 'package:mobile_app/features/favorite_store/data/datasources/favorite_store_local_datasource.dart';
import 'package:mobile_app/features/favorite_store/data/datasources/favorite_store_remote_datasource.dart';
import 'package:mobile_app/features/favorite_store/data/repositories/favorite_store_repository_impl.dart';
import 'package:mobile_app/features/favorite_store/domain/repositories/favorite_store_repository.dart';

import '../../features/auth/data/datasources/auth_datasource.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_mock_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/profile/data/datasources/profile_datasource.dart';
import '../../features/profile/data/datasources/profile_local_datasource.dart';
import '../../features/profile/data/datasources/profile_mock_datasource.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/order/data/datasources/order_datasource.dart';
import '../../features/order/data/datasources/order_mock_datasource.dart';
import '../../features/order/data/datasources/order_remote_datasource.dart';
import '../../features/order/data/repositories/order_repository_impl.dart';
import '../../features/order/domain/repositories/order_repository.dart';
import '../../features/review/data/datasources/review_datasource.dart';
import '../../features/review/data/datasources/review_mock_datasource.dart';
import '../../features/review/data/datasources/review_remote_datasource.dart';
import '../../features/review/data/repositories/review_repository_impl.dart';
import '../../features/review/domain/repositories/review_repository.dart';
import '../../features/cart/data/datasources/cart_datasource.dart';
import '../../features/cart/data/datasources/cart_mock_datasource.dart';
import '../../features/cart/data/datasources/cart_remote_datasource.dart';
import '../../features/cart/data/repositories/cart_repository_impl.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/address/data/datasources/address_datasource.dart';
import '../../features/address/data/datasources/address_local_datasource.dart';
import '../../features/address/data/datasources/address_mock_datasource.dart';
import '../../features/address/data/datasources/address_remote_datasource.dart';
import '../../features/address/data/repositories/address_repository_impl.dart';
import '../../features/address/domain/repositories/address_repository.dart';
import '../../features/rider/data/datasources/rider_remote_datasource.dart';
import '../../features/rider/data/repositories/rider_repository_impl.dart';
import '../../features/rider/domain/repositories/rider_repository.dart';
import '../config/app_config.dart';
import '../network/dio_client.dart';
import '../network/socket_client.dart';
import '../services/connection_socket_handler.dart';
import '../services/connection_socket_handler_impl.dart';
import '../services/connection_socket_handler_mock.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/subscription_socket_handler.dart';
import '../services/subscription_socket_handler_impl.dart';
import '../services/subscription_socket_handler_mock.dart';
import '../storage/app_storage.dart';
import '../storage/secure_storage.dart';
import '../../features/notification/data/datasources/notification_datasource.dart';
import '../../features/notification/data/datasources/notification_remote_datasource.dart';
import '../../features/notification/data/repositories/notification_repository_impl.dart';
import '../../features/notification/domain/repositories/notification_repository.dart';
import '../../features/notification/data/services/notification_socket_handler.dart';
import '../../features/notification/data/services/notification_socket_handler_impl.dart';
import '../../features/notification/data/services/notification_socket_handler_mock.dart';
import '../../features/order/data/services/order_socket_handler.dart';
import '../../features/order/data/services/order_socket_handler_impl.dart';
import '../../features/order/data/services/order_socket_handler_mock.dart';

final sl = GetIt.instance;

/// Flag to use mock implementations when APIs are not available
bool _useMocks = false;

/// Check if mock mode is enabled
bool isMockModeEnabled() {
  return _useMocks;
}

/// Initialize service locator
Future<void> init() async {
  // Set up mock mode based on environment
  _useMocks = AppConfig().environment == Environment.dev;

  // Core
  sl.registerLazySingleton(() => DioClient());
  sl.registerLazySingleton(() => SocketClient());
  sl.registerLazySingleton(() => SecureStorage());
  sl.registerLazySingleton(() => AppStorage());
  sl.registerLazySingleton(
    () => InternetConnection.createInstance(
      customCheckOptions: [
        InternetCheckOption(
          uri: Uri.parse("https://dns.google/resolve?name=google.com"),
        ),
        InternetCheckOption(
          uri: Uri.parse(
            "https://cloudflare-dns.com/dns-query?name=google.com",
          ),
        ),
        InternetCheckOption(uri: Uri.parse("https://1.1.1.1/cdn-cgi/trace")),
      ],
    ),
  );

  // Location Services
  sl.registerLazySingleton(() => LocationService());
  sl.registerLazySingleton(() => GeocodingService());

  // Auth Feature
  _initAuthFeature();

  // Profile Feature
  _initProfileFeature();

  // Store Feature
  _initStoreFeature();

  // Favorite store (customer)
  _initFavoriteStoreFeature();

  // Menu Feature
  _initMenuFeature();

  // Order Feature
  _initOrderFeature();

  // Review Feature
  _initReviewFeature();

  // Cart Feature
  _initCartFeature();

  // Address Feature
  _initAddressFeature();

  // Rider Feature
  _initRiderFeature();

  // Admin Feature
  _initAdminFeature();

  // Notification Feature
  _initNotificationFeature();

  // Socket Handlers
  _initSocketHandlers();

  // After token refresh, socket must reconnect with new token so join room etc. get correct auth
  sl<DioClient>().onTokenRefreshed = () {
    sl<SocketClient>().updateAuthToken();
  };
}

/// Initialize auth feature dependencies
void _initAuthFeature() {
  // Local DataSource (always uses real storage)
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl<SecureStorage>()),
  );

  // Remote DataSource (can be mocked)
  sl.registerLazySingleton<AuthDataSource>(
    () => _useMocks
        ? AuthMockDataSource()
        : AuthRemoteDataSource(dioClient: sl()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(),
    ),
  );
}

void _initProfileFeature() {
  // Local DataSource (always uses real storage)
  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(sl<AppStorage>()),
  );

  // Remote DataSource (can be mocked)
  sl.registerLazySingleton<ProfileDatasource>(
    () => _useMocks
        ? ProfileMockDatasource()
        : ProfileRemoteDatasource(dioClient: sl()),
  );

  // Repositories
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      dataSource: sl<ProfileDatasource>(),
      localDataSource: sl<ProfileLocalDataSource>(),
    ),
  );
}

void _initStoreFeature() {
  // Local DataSource (always uses real storage)
  sl.registerLazySingleton<StoreLocalDataSource>(
    () => StoreLocalDataSourceImpl(sl<AppStorage>()),
  );

  // Remote DataSource (can be mocked)
  sl.registerLazySingleton<StoreDatasource>(
    () => _useMocks
        ? StoreMockDatasource()
        : StoreRemoteDatasource(dioClient: sl()),
  );

  // Repositories
  sl.registerLazySingleton<StoreRepository>(
    () => StoreRepositoryImpl(
      remoteDataSource: sl<StoreDatasource>(),
      localDataSource: sl<StoreLocalDataSource>(),
      authRepository: sl<AuthRepository>(),
    ),
  );
}

void _initFavoriteStoreFeature() {
  sl.registerLazySingleton<FavoriteStoreLocalDataSource>(
    () => FavoriteStoreLocalDataSourceImpl(sl<AppStorage>()),
  );

  // Always use remote for favorite stores so favorite list reflects real backend data.
  sl.registerLazySingleton<FavoriteStoreDatasource>(
    () => FavoriteStoreRemoteDatasource(dioClient: sl()),
  );

  sl.registerLazySingleton<FavoriteStoreRepository>(
    () => FavoriteStoreRepositoryImpl(
      remoteDataSource: sl<FavoriteStoreDatasource>(),
      localDataSource: sl<FavoriteStoreLocalDataSource>(),
    ),
  );
}

void _initMenuFeature() {
  // DataSources (supports mock mode when Environment.dev)
  sl.registerLazySingleton<MenuDatasource>(
    () => _useMocks
        ? MenuMockDatasource()
        : MenuRemoteDatasource(dioClient: sl()),
  );

  // Repositories
  sl.registerLazySingleton<MenuRepository>(
    () => MenuRepositoryImpl(remoteDataSource: sl()),
  );
}

void _initOrderFeature() {
  // DataSources
  sl.registerLazySingleton<OrderDatasource>(
    () => _useMocks
        ? OrderMockDatasource()
        : OrderRemoteDatasource(dioClient: sl()),
  );

  // Repositories
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(remoteDataSource: sl()),
  );
}

void _initReviewFeature() {
  sl.registerLazySingleton<ReviewDatasource>(
    () => _useMocks
        ? ReviewMockDatasource()
        : ReviewRemoteDatasource(dioClient: sl()),
  );
  sl.registerLazySingleton<ReviewRepository>(
    () => ReviewRepositoryImpl(remoteDataSource: sl()),
  );
}

void _initCartFeature() {
  // DataSources
  sl.registerLazySingleton<CartDatasource>(
    () => _useMocks
        ? CartMockDatasource()
        : CartRemoteDatasource(dioClient: sl()),
  );

  // Repositories
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(remoteDataSource: sl()),
  );
}

void _initAddressFeature() {
  // Local DataSource (always uses real storage)
  sl.registerLazySingleton<AddressLocalDataSource>(
    () => AddressLocalDataSourceImpl(sl<AppStorage>()),
  );

  // Remote DataSource (can be mocked)
  sl.registerLazySingleton<AddressDatasource>(
    () => _useMocks
        ? AddressMockDatasource()
        : AddressRemoteDatasource(dioClient: sl()),
  );

  // Repositories
  sl.registerLazySingleton<AddressRepository>(
    () => AddressRepositoryImpl(remoteDataSource: sl()),
  );
}

void _initRiderFeature() {
  sl.registerLazySingleton<RiderRemoteDataSource>(
    () => RiderRemoteDataSource(dioClient: sl()),
  );

  sl.registerLazySingleton<RiderRepository>(
    () => RiderRepositoryImpl(
      remoteDataSource: sl(),
      authRepository: sl<AuthRepository>(),
    ),
  );
}

void _initAdminFeature() {
  sl.registerLazySingleton<AdminDatasource>(
    () => AdminRemoteDatasource(dioClient: sl()),
  );

  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(dataSource: sl<AdminDatasource>()),
  );
}

void _initNotificationFeature() {
  sl.registerLazySingleton<NotificationDatasource>(
    () => NotificationRemoteDatasource(dioClient: sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDataSource: sl()),
  );
}

/// Initialize socket handlers
void _initSocketHandlers() {
  // Connection Handler
  sl.registerLazySingleton<ConnectionSocketHandler>(
    () => _useMocks
        ? ConnectionSocketHandlerMock()
        : ConnectionSocketHandlerImpl(socketClient: sl()),
  );

  // Subscription Handler
  sl.registerLazySingleton<SubscriptionSocketHandler>(
    () => _useMocks
        ? SubscriptionSocketHandlerMock()
        : SubscriptionSocketHandlerImpl(socketClient: sl()),
  );

  // Order Handler
  sl.registerLazySingleton<OrderSocketHandler>(
    () => _useMocks
        ? OrderSocketHandlerMock()
        : OrderSocketHandlerImpl(
            socketClient: sl(),
            connectionHandler: sl(),
            authRepository: sl<AuthRepository>(),
          ),
  );

  // Notification Handler
  sl.registerLazySingleton<NotificationSocketHandler>(
    () => _useMocks
        ? NotificationSocketHandlerMock()
        : NotificationSocketHandlerImpl(socketClient: sl()),
  );
}

/// Toggle between mock and real implementations.
/// Returns `true` when dependencies (including socket handlers) were re-registered.
bool toggleMockMode(bool useMocks) {
  if (_useMocks != useMocks) {
    _useMocks = useMocks;
    // Re-register auth datasource
    if (sl.isRegistered<AuthDataSource>()) {
      sl.unregister<AuthDataSource>();
    }
    sl.registerLazySingleton<AuthDataSource>(
      () => _useMocks
          ? AuthMockDataSource()
          : AuthRemoteDataSource(dioClient: sl()),
    );

    // Re-register menu datasource and repository
    if (sl.isRegistered<MenuRepository>()) {
      sl.unregister<MenuRepository>();
    }
    if (sl.isRegistered<MenuDatasource>()) {
      sl.unregister<MenuDatasource>();
    }
    sl.registerLazySingleton<MenuDatasource>(
      () => _useMocks
          ? MenuMockDatasource()
          : MenuRemoteDatasource(dioClient: sl()),
    );
    sl.registerLazySingleton<MenuRepository>(
      () => MenuRepositoryImpl(remoteDataSource: sl()),
    );

    // Re-register socket handlers
    if (sl.isRegistered<ConnectionSocketHandler>()) {
      sl.unregister<ConnectionSocketHandler>();
    }
    if (sl.isRegistered<SubscriptionSocketHandler>()) {
      sl.unregister<SubscriptionSocketHandler>();
    }
    if (sl.isRegistered<OrderSocketHandler>()) {
      sl.unregister<OrderSocketHandler>();
    }
    if (sl.isRegistered<NotificationSocketHandler>()) {
      sl.unregister<NotificationSocketHandler>();
    }
    _initSocketHandlers();
    return true;
  }
  return false;
}
