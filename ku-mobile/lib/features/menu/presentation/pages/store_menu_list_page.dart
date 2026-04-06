import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/providers/store_provider.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/presentation/controllers/location_controller.dart';
import 'package:mobile_app/features/menu/presentation/controllers/menu_controller.dart';
import 'package:mobile_app/features/menu/presentation/widgets/store_menu_list/store_menu_list_body_widget.dart';
import 'package:mobile_app/features/menu/presentation/widgets/store_menu_list/store_menu_list_bottom_bar_widget.dart';

/// Page for displaying store menu list.
/// Receives storeId from route parameter; store details are loaded from GET /store/detail/:store_id.
class StoreMenuListPage extends ConsumerStatefulWidget {
  final String storeId;
  final TransportType orderType;

  const StoreMenuListPage({
    super.key,
    required this.storeId,
    required this.orderType,
  });

  @override
  ConsumerState<StoreMenuListPage> createState() => _StoreMenuListPageState();
}

class _StoreMenuListPageState extends ConsumerState<StoreMenuListPage> {
  static const double _scrollThreshold = 100.0;

  final ScrollController _scrollController = ScrollController();
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final storeId = int.parse(widget.storeId);
      ref
          .read(menuControllerProvider.notifier)
          .findMenusList(storeId: storeId);
      await ref.read(cartControllerProvider.notifier).getCartItems();

      double? lat;
      double? lng;
      final carts = ref.read(cartControllerProvider).valueOrNull ?? [];
      final cartForStore =
          carts.where((c) => c.storeId == storeId).toList();
      if (cartForStore.isNotEmpty) {
        lat = cartForStore.first.snapshotLatitude;
        lng = cartForStore.first.snapshotLongitude;
      } else {
        final addressDs = sl<AddressLocalDataSource>();
        final current = await addressDs.getCurrentLocationAddress();
        if (current != null) {
          lat = current.latitude;
          lng = current.longitude;
        } else {
          final locState = ref.read(locationControllerProvider);
          final pos = locState.valueOrNull?.currentPosition;
          if (pos != null) {
            lat = pos.latitude;
            lng = pos.longitude;
          }
        }
      }
      final latitude = lat ?? 13.7563;
      final longitude = lng ?? 100.5018;
      await ref
          .read(storeDetailControllerProvider(storeId).notifier)
          .getStoreDetail(
            storeId: storeId,
            latitude: latitude,
            longitude: longitude,
          );
    });
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final nextShowTitle = offset >= _scrollThreshold;
    if (nextShowTitle == _showTitle) return;
    setState(() => _showTitle = nextShowTitle);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartControllerProvider);
    final storeId = int.tryParse(widget.storeId);
    final storeDetailState = storeId != null
        ? ref.watch(storeDetailControllerProvider(storeId))
        : null;
    final store = storeDetailState?.valueOrNull;
    final isStoreLoading = storeDetailState?.isLoading ?? false;

    return Scaffold(
      bottomNavigationBar: StoreMenuListBottomBarWidget.buildOrNull(
        cartState,
        widget.storeId,
      ),
      body: StoreMenuListBodyWidget(
        scrollController: _scrollController,
        showTitle: _showTitle,
        store: store,
        isStoreLoading: isStoreLoading,
        onBack: () => Navigator.of(context).pop(),
        storeId: widget.storeId,
        orderType: widget.orderType,
      ),
    );
  }
}
