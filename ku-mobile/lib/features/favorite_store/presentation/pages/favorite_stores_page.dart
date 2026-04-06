import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/address_provider.dart';
import 'package:mobile_app/core/providers/location_permission_provider.dart'
    show LocationPermissionState, locationPermissionStateProvider;
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/entities/current_location_address.dart';
import 'package:mobile_app/features/favorite_store/presentation/controllers/favorite_store_page_controller.dart';
import 'package:mobile_app/features/favorite_store/presentation/widgets/favorite_store_list_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_card_widget.dart';

class FavoriteStoresPage extends ConsumerStatefulWidget {
  const FavoriteStoresPage({super.key});

  @override
  ConsumerState<FavoriteStoresPage> createState() => _FavoriteStoresPageState();
}

class _FavoriteStoresPageState extends ConsumerState<FavoriteStoresPage> {
  final ScrollController _scrollController = ScrollController();
  bool _hasHandledGrant = false;
  bool _isListeningPermission = false;
  bool _isResolvingAfterGrant = false;
  bool _isInitializingFromSavedLocation = false;
  bool _hasResolvedLatLng = false;
  double _lastLatitude = 13.7563;
  double _lastLongitude = 100.5018;
  static const double _loadMoreThreshold = 200;

  Future<void> _fetchFavoriteStores({
    required double latitude,
    required double longitude,
  }) async {
    await ref
        .read(favoriteStorePageControllerProvider.notifier)
        .findFavoriteStoresPaging(
          page: 1,
          pageSize: 10,
          latitude: latitude,
          longitude: longitude,
        );
  }

  Future<void> _resolveLatLngAndFetchAfterGrant() async {
    if (_isResolvingAfterGrant || _hasResolvedLatLng) return;
    _isResolvingAfterGrant = true;

    try {
      final addressLocalDataSource = sl<AddressLocalDataSource>();
      final saved = await addressLocalDataSource.getCurrentLocationAddress();

      if (saved != null) {
        if (!mounted) return;
        setState(() {
          _lastLatitude = saved.latitude;
          _lastLongitude = saved.longitude;
          _hasResolvedLatLng = true;
        });
        ref.invalidate(currentAddressProvider);
        await _fetchFavoriteStores(
          latitude: saved.latitude,
          longitude: saved.longitude,
        );
        return;
      }

      final locationService = sl<LocationService>();
      final position = await locationService.getCurrentLocation();
      if (position == null) return;

      final gpsLat = position.latitude;
      final gpsLng = position.longitude;

      await ref
          .read(locationControllerProvider.notifier)
          .findNearestAddress(
            latitude: gpsLat,
            longitude: gpsLng,
            radiusInKm: 0.2,
          );
      final nearest = ref
          .read(locationControllerProvider)
          .valueOrNull
          ?.nearestAddress;

      var resolvedLat = gpsLat;
      var resolvedLng = gpsLng;

      if (nearest != null) {
        resolvedLat = nearest.latitude;
        resolvedLng = nearest.longitude;
        await addressLocalDataSource.saveCurrentLocationAddress(
          CurrentLocationAddress.fromAddress(nearest),
        );
      } else {
        await ref
            .read(locationControllerProvider.notifier)
            .saveCurrentLocationToLocal();
      }

      ref.invalidate(currentAddressProvider);
      if (!mounted) return;
      setState(() {
        _lastLatitude = resolvedLat;
        _lastLongitude = resolvedLng;
        _hasResolvedLatLng = true;
      });
      await _fetchFavoriteStores(latitude: resolvedLat, longitude: resolvedLng);
    } finally {
      _isResolvingAfterGrant = false;
    }
  }

  void _onScrollNotification(ScrollNotification notification) {
    if (!_hasResolvedLatLng) return;
    final storeState = ref
        .read(favoriteStorePageControllerProvider)
        .valueOrNull;
    if (storeState == null || !storeState.hasMore || storeState.isLoadingMore) {
      return;
    }
    final metrics = notification.metrics;
    if (metrics.pixels >= metrics.maxScrollExtent - _loadMoreThreshold) {
      ref
          .read(favoriteStorePageControllerProvider.notifier)
          .loadMoreFavoriteStores(
            latitude: _lastLatitude,
            longitude: _lastLongitude,
          );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isListeningPermission) {
      _isListeningPermission = true;
      ref.listen<AsyncValue<LocationPermissionState>>(
        locationPermissionStateProvider,
        (previous, next) async {
          final prev = previous?.valueOrNull;
          final curr = next.valueOrNull;
          if (curr != LocationPermissionState.granted) return;
          if (prev == LocationPermissionState.granted) return;
          if (_hasHandledGrant) return;
          _hasHandledGrant = true;
          await _resolveLatLngAndFetchAfterGrant();
        },
      );
    }

    final permissionState = ref
        .watch(locationPermissionStateProvider)
        .valueOrNull;
    ref.watch(locationControllerProvider);
    // Keeps [favoriteStorePageControllerProvider] alive while this page is open
    // (AutoDispose + fetch via read only would dispose during await before list watches).
    ref.watch(favoriteStorePageControllerProvider);

    if (!_hasResolvedLatLng &&
        !_isInitializingFromSavedLocation &&
        !_isResolvingAfterGrant) {
      _isInitializingFromSavedLocation = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _resolveLatLngAndFetchAfterGrant();
        _isInitializingFromSavedLocation = false;
      });
    }

    if (permissionState == LocationPermissionState.granted &&
        !_hasHandledGrant &&
        !_hasResolvedLatLng) {
      _hasHandledGrant = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _resolveLatLngAndFetchAfterGrant();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ร้านโปรด'),
        backgroundColor: AppColors.backgroundLight,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _onScrollNotification(notification);
          return false;
        },
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            if (!_hasResolvedLatLng)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const StoreCardWidget(),
                  childCount: 5,
                ),
              )
            else
              FavoriteStoreListWidget(
                latitude: _lastLatitude,
                longitude: _lastLongitude,
              ),
          ],
        ),
      ),
    );
  }
}
