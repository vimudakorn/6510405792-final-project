import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/storage/app_storage.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/core/routes/address_routes.dart';
import 'package:mobile_app/core/routes/app_routes.dart';
import 'package:mobile_app/core/routes/auth_routes.dart';
import 'package:mobile_app/core/routes/cart_routes.dart';
import 'package:mobile_app/core/routes/menu_routes.dart';
import 'package:mobile_app/core/routes/order_routes.dart';
import 'package:mobile_app/core/routes/rider_routes.dart';
import 'package:mobile_app/core/routes/store_routes.dart';
import 'auth_provider.dart'; // Includes authControllerProvider + AuthState
import 'location_permission_provider.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final _routerRefreshNotifierProvider = Provider<_RouterRefreshNotifier>((ref) {
  final notifier = _RouterRefreshNotifier();

  ref.listen(authControllerProvider, (_, __) {
    notifier.refresh();
  });

  ref.listen(locationPermissionStateProvider, (_, __) {
    notifier.refresh();
  });

  ref.onDispose(notifier.dispose);
  return notifier;
});

String _getDefaultRouteForTemplate(UserTemplateType template) {
  switch (template) {
    case UserTemplateType.user:
      return '/';
    case UserTemplateType.store:
      return '/page/store/order';
    case UserTemplateType.admin:
      return '/admin/report';
    case UserTemplateType.rider:
      return '/page/rider/order';
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(_routerRefreshNotifierProvider);
  final appStorage = AppStorage();

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    routes: [
      ...AppRoutes.getRoutes(),
      ...AuthRoutes.getRoutes(),
      ...StoreRoutes.getRoutes(),
      ...RiderRoutes.getRoutes(),
      ...MenuRoutes.getRoutes(),
      ...OrderRoutes.getRoutes(),
      ...CartRoutes.getRoutes(),
      ...AddressRoutes.getRoutes(),
    ],
    redirect: (context, state) async {
      final authState = ref.read(authControllerProvider);
      final isLoggedIn = authState.isAuthenticated;
      final locationPermissionAsync = ref.read(locationPermissionStateProvider);
      final storedTemplate = await appStorage.getCurrentTemplateType();
      final defaultRoute = _getDefaultRouteForTemplate(
        storedTemplate ?? UserTemplateType.user,
      );

      // Skip permission check for auth pages and permission denied page
      if (state.uri.path.startsWith('/auth/') ||
          state.uri.path == '/address/location-permission-denied') {
        // Only check auth redirect for auth pages
        if (isLoggedIn && state.uri.path.startsWith('/auth/')) {
          return defaultRoute;
        }
        return null;
      }

      // Check auth first
      if (!isLoggedIn) {
        return '/auth/login';
      }

      // Respect persisted template route after app restart/login
      if (state.uri.path == '/' && defaultRoute != '/') {
        return defaultRoute;
      }

      // Check location permission state for authenticated users
      final permissionState = locationPermissionAsync.valueOrNull;

      // If loading or waiting, allow to go to home (will show shimmer)
      if (locationPermissionAsync.isLoading ||
          permissionState == LocationPermissionState.loading ||
          permissionState == LocationPermissionState.waiting) {
        return null; // Let it go to home page, which will show loading
      }

      // If denied, redirect to denied page
      if (permissionState == LocationPermissionState.denied &&
          state.uri.path != '/address/location-permission-denied') {
        return '/address/location-permission-denied';
      }

      // If granted and on denied page, go to home
      if (permissionState == LocationPermissionState.granted &&
          state.uri.path == '/address/location-permission-denied') {
        return defaultRoute;
      }

      return null;
    },
  );
});
