import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/browse_transport_type_provider.dart';
import 'package:mobile_app/core/providers/location_permission_provider.dart'
    show LocationPermissionState, locationPermissionStateProvider;
import 'package:mobile_app/core/providers/store_provider.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/entities/current_location_address.dart';
import 'package:mobile_app/features/store/presentation/providers/store_list_filter_provider.dart';
import 'package:mobile_app/features/store/presentation/providers/recommendations_store_provider.dart';
import 'package:mobile_app/features/store/presentation/state/store_list_filter_state.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/address_header_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/cart_floating_action_button_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/gradient_background_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/order_type_buttons_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/recommend_store_scroll_bar_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_card_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/menu_recommendation_spin_wheel_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_list_filter_row_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_search_bar_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_list_widget.dart';
import 'package:mobile_app/core/providers/address_provider.dart';

class HomeStoresPage extends ConsumerStatefulWidget {
  const HomeStoresPage({super.key});

  @override
  ConsumerState<HomeStoresPage> createState() => _HomeStoresPageState();
}

class _HomeStoresPageState extends ConsumerState<HomeStoresPage> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  final double _gradientHeight = 350.0.h;
  bool _hasLoadedStores = false;
  bool _hasHandledGrant = false;
  bool _isListeningPermission = false;
  bool _isResolvingAfterGrant = false;
  bool _isInitializingFromSavedLocation = false;
  bool _hasResolvedLatLng = false;
  double _lastLatitude = 13.7563;
  double _lastLongitude = 100.5018;
  static const double _loadMoreThreshold = 200;
  static const Color _pickupHomeAccent = Color.fromARGB(255, 0, 100, 214);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    });
  }

  String _storeListQuery() {
    final browse = ref.read(browseTransportTypeNotifierProvider);
    return buildStoreListQuery(
      ref.read(storeListFilterNotifierProvider),
      isPickupHomeMode: browse == TransportType.pickup,
    );
  }

  void _onHomeOrderTypeChanged(OrderType type) {
    final transport = type == OrderType.pickup
        ? TransportType.pickup
        : TransportType.delivery;
    ref
        .read(browseTransportTypeNotifierProvider.notifier)
        .setBrowseTransportType(transport)
        .then((_) {
          if (!mounted) return;
          if (type == OrderType.pickup) {
            ref
                .read(storeListFilterNotifierProvider.notifier)
                .setOrderType(null);
          }
          _refetchStoresWithFilter();
        });
  }

  Future<void> _fetchStoresForLocation({
    required double latitude,
    required double longitude,
  }) async {
    final filterQuery = _storeListQuery();
    await ref
        .read(storeControllerProvider.notifier)
        .findStoresPaging(
          page: 1,
          pageSize: 10,
          search: '',
          sortField: 'rating',
          sortType: 'desc',
          query: filterQuery,
          latitude: latitude,
          longitude: longitude,
        );
  }

  Future<void> _openAddressAndRefetch() async {
    final selectedAddress = await context.push<Address>('/address');
    if (!mounted || selectedAddress == null) return;

    final latitude = selectedAddress.latitude;
    final longitude = selectedAddress.longitude;

    setState(() {
      _lastLatitude = latitude;
      _lastLongitude = longitude;
      _hasLoadedStores = true;
      _hasResolvedLatLng = true;
    });

    ref.invalidate(recommendationsStoreProvider((latitude, longitude)));
    await _fetchStoresForLocation(latitude: latitude, longitude: longitude);
  }

  Future<void> _resolveLatLngAndFetchAfterGrant() async {
    if (_isResolvingAfterGrant || _hasResolvedLatLng) return;
    _isResolvingAfterGrant = true;

    try {
      final addressLocalDataSource = sl<AddressLocalDataSource>();
      final saved = await addressLocalDataSource.getCurrentLocationAddress();

      // Keep using previously selected/saved location when available.
      // Do not recalculate GPS on normal page re-entry.
      if (saved != null) {
        if (!mounted) return;
        setState(() {
          _lastLatitude = saved.latitude;
          _lastLongitude = saved.longitude;
          _hasResolvedLatLng = true;
          _hasLoadedStores = true;
        });
        ref.invalidate(currentAddressProvider);
        ref.invalidate(
          recommendationsStoreProvider((saved.latitude, saved.longitude)),
        );
        await _fetchStoresForLocation(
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

      // Find nearest address within 200m.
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

      double resolvedLat = gpsLat;
      double resolvedLng = gpsLng;

      if (nearest != null) {
        // Use nearest address lat/lng + name as the current address.
        resolvedLat = nearest.latitude;
        resolvedLng = nearest.longitude;
        final addressLocalDataSource = sl<AddressLocalDataSource>();
        await addressLocalDataSource.saveCurrentLocationAddress(
          CurrentLocationAddress.fromAddress(nearest),
        );
      } else {
        // No nearby address found; keep current GPS lat/lng as resolved.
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
        _hasLoadedStores = true;
      });

      ref.invalidate(recommendationsStoreProvider((resolvedLat, resolvedLng)));
      await _fetchStoresForLocation(
        latitude: resolvedLat,
        longitude: resolvedLng,
      );
    } finally {
      _isResolvingAfterGrant = false;
    }
  }

  Widget _buildRecommendationShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 16, bottom: 8),
          child: Text('ร้านแนะนำ'),
        ),
        SizedBox(
          height: 170.h,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, __) => SizedBox(width: 12.w),
            itemBuilder: (context, _) => Container(
              width: 150.w,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _refetchStoresWithFilter() {
    if (!_hasLoadedStores || !_hasResolvedLatLng) return;
    final filterQuery = _storeListQuery();
    ref
        .read(storeControllerProvider.notifier)
        .findStoresPaging(
          page: 1,
          pageSize: 10,
          search: '',
          sortField: 'rating',
          sortType: 'desc',
          query: filterQuery,
          latitude: _lastLatitude,
          longitude: _lastLongitude,
        );
  }

  void _onScrollNotification(ScrollNotification notification) {
    if (!_hasResolvedLatLng) return;
    final storeState = ref.read(storeControllerProvider).valueOrNull;
    if (storeState == null || !storeState.hasMore || storeState.isLoadingMore)
      return;
    final metrics = notification.metrics;
    if (metrics.pixels >= metrics.maxScrollExtent - _loadMoreThreshold) {
      ref
          .read(storeControllerProvider.notifier)
          .loadMoreStores(latitude: _lastLatitude, longitude: _lastLongitude);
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

    // Watch location permission state (used by listener + header gating).
    final permissionState = ref
        .watch(locationPermissionStateProvider)
        .valueOrNull;
    // Keep location controller watched so permission-grant flow can use it via notifier.
    ref.watch(locationControllerProvider);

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

    // SliverAppBar: pinned and floating when scrolling up
    bool pinned = true;
    bool snap = false;
    bool floating = true;
    // final authState = ref.watch(authControllerProvider);

    // AppBar expanded height: Toolbar + Buttons + spacings (~85.h)
    final double appBarExpandedHeight = 85.h;

    // Opacity: gradient fades out as user scrolls up (0.0 = gone, 1.0 = full)
    double opacity =
        1.0 - ((_scrollOffset / _gradientHeight) * 1.5).clamp(0.0, 1.0);

    final browseTransport = ref.watch(browseTransportTypeNotifierProvider);
    final isPickupHome = browseTransport == TransportType.pickup;
    final homeOrderType = isPickupHome ? OrderType.pickup : OrderType.delivery;

    final Color barTint = isPickupHome ? _pickupHomeAccent : AppColors.primary;
    // SliverAppBar background: transparent when at top, primary tint when scrolled
    Color appBarBackgroundColor = _scrollOffset > 0
        ? Color.lerp(barTint, Colors.white, 0.3) ?? barTint
        : Colors.transparent;

    return Scaffold(
      body: Stack(
        children: [
          // Gradient behind content
          GradientBackgroundWidget(
            opacity: opacity,
            height: _gradientHeight,
            topGradientColor: isPickupHome ? _pickupHomeAccent : null,
          ),

          // Transparent background so gradient is visible
          Container(
            color: Colors.transparent,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                _onScrollNotification(notification);
                return false;
              },
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // Section 1: AppBar (Address + Buttons), floats when scrolling up
                  SliverAppBar(
                    expandedHeight: appBarExpandedHeight,
                    collapsedHeight: kToolbarHeight,
                    pinned: pinned,
                    snap: snap,
                    floating: floating,
                    backgroundColor: appBarBackgroundColor,
                    elevation: 0,

                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        color: Colors.transparent,
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Space for Address title when expanded
                                SizedBox(height: kToolbarHeight + 10.h),

                                // Delivery / Pickup buttons
                                OrderTypeButtonsWidget(
                                  selectedType: homeOrderType,
                                  onTypeChanged: _onHomeOrderTypeChanged,
                                  accentColor: isPickupHome
                                      ? _pickupHomeAccent
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    title: AddressHeaderWidget(
                      onTap: _openAddressAndRefetch,
                      onFavoriteTap: () => context.push('/favorite/stores'),
                    ),
                    titleSpacing: 16,
                  ),

                  // Section 2: Search + Recommend (visible only at top)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 10.h,
                        horizontal: 0.w,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StoreSearchBarWidget(
                            isLoading:
                                ref.watch(storeControllerProvider).isLoading ||
                                (ref
                                        .watch(storeControllerProvider)
                                        .valueOrNull
                                        ?.isLoadingMore ??
                                    false),
                            onSearchChanged: (value) {
                              ref
                                  .read(
                                    storeListFilterNotifierProvider.notifier,
                                  )
                                  .setSearch(value.isEmpty ? null : value);
                              _refetchStoresWithFilter();
                            },
                            onSpinWheelTap: _hasResolvedLatLng
                                ? () {
                                    showDialog<void>(
                                      context: context,
                                      useRootNavigator: true,
                                      barrierColor: Colors.black54,
                                      barrierDismissible: true,
                                      builder: (context) => Dialog(
                                        backgroundColor: Colors.transparent,
                                        insetPadding: EdgeInsets.zero,
                                        child:
                                            MenuRecommendationSpinWheelWidget(
                                              latitude: _lastLatitude,
                                              longitude: _lastLongitude,
                                            ),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                          if (_hasResolvedLatLng)
                            RecommendStoreScrollBarWidget(
                              latitude: _lastLatitude,
                              longitude: _lastLongitude,
                            )
                          else
                            _buildRecommendationShimmer(),
                        ],
                      ),
                    ),
                  ),

                  // Filter row above store list
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 12.h, bottom: 4.h),
                      child: StoreListFilterRowWidget(
                        onFilterChanged: _refetchStoresWithFilter,
                        hidePickupOrderChip: isPickupHome,
                      ),
                    ),
                  ),

                  // Section 3: Store list (paging)
                  if (!_hasResolvedLatLng)
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => const StoreCardWidget(),
                        childCount: 5,
                      ),
                    )
                  else
                    const StoreListWidget(),
                ],
              ),
            ),
          ),

          // Cart FAB
          const CartFloatingActionButtonWidget(),
        ],
      ),
    );
  }
}
