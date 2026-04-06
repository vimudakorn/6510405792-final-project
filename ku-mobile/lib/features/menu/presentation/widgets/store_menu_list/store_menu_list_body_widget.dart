import 'package:flutter/material.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/menu/presentation/widgets/store_menu_list/menu_list_widget.dart';
import 'package:mobile_app/features/menu/presentation/widgets/store_menu_list/store_menu_list_app_bar_widget.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';

/// Body of store menu list page: CustomScrollView with app bar + menu list.
/// Page owns [scrollController] and topic state; this widget is purely presentational.
class StoreMenuListBodyWidget extends StatelessWidget {
  final ScrollController scrollController;
  final bool showTitle;
  final Store? store;
  final bool isStoreLoading;
  final VoidCallback onBack;
  final VoidCallback? onMoreTap;
  final String storeId;
  final TransportType orderType;

  const StoreMenuListBodyWidget({
    super.key,
    required this.scrollController,
    required this.showTitle,
    this.store,
    this.isStoreLoading = false,
    required this.onBack,
    this.onMoreTap,
    required this.storeId,
    required this.orderType,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      physics: const ClampingScrollPhysics(),
      slivers: [
        StoreMenuListAppBarWidget(
          showTitle: showTitle,
          title: store?.storeName ?? 'เมนูร้านค้า',
          isTitleLoading: isStoreLoading,
          onBack: onBack,
          onMoreTap: onMoreTap,
        ),
        MenuListWidget(
          storeCoverImageUrl: store?.storeImage,
          storeName: store?.storeName,
          store: store,
          isStoreLoading: isStoreLoading,
          scrollController: scrollController,
          storeId: storeId,
          orderType: orderType,
        ),
      ],
    );
  }
}
