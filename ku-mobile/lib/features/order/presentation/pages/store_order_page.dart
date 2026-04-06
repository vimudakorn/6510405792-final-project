import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/presentation/controllers/new_orders_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order/new_orders_carousel_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order/order_list_widget.dart';
import 'package:mobile_app/features/store/presentation/controllers/user_store_controller.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_search_bar_widget.dart';

class StoreOrderPage extends ConsumerStatefulWidget {
  const StoreOrderPage({super.key});

  @override
  ConsumerState<StoreOrderPage> createState() => _StoreOrderPageState();
}

class _StoreOrderPageState extends ConsumerState<StoreOrderPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSearchMode = false;
  FocusNode? _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();
    _searchController.addListener(() {
      setState(() {}); // Update to show/hide clear button
    });
    // Listen to scroll events to close search when scrolling
    _scrollController.addListener(() {
      if (_isSearchMode && _scrollController.hasClients) {
        // Close search when user starts scrolling
        if (_scrollController.offset > 0) {
          _closeSearchMode();
        }
      }
    });
    // Fetch orders when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Load store (tries local storage first, then API if needed)
      await ref.read(userStoreControllerProvider.notifier).loadStore();

      // Get store ID from controller state
      final storeState = ref.read(userStoreControllerProvider);
      final storeId = storeState.value?.storeId;

      if (storeId != null) {
        // New orders: (1) REST pending list, (2) same store + `pending` via socket
        // (`order_status_update` / `order_tracking`) in [NewOrdersController].
        ref
            .read(newOrdersControllerProvider.notifier)
            .findNewOrders(
              storeId: storeId,
              page: 1,
              pageSize: 10,
              sortField: 'created_at',
              sortType: 'desc',
            );

        // Fetch all orders for this store
        ref
            .read(orderControllerProvider.notifier)
            .findOrderHistoryPagination(
              page: 1,
              pageSize: 10,
              search: 'store_id=$storeId',
              sortField: 'created_at',
              sortType: 'desc',
              type: 'store',
            );
      } else {
        // Fetch all orders (if no store ID available)
        ref
            .read(orderControllerProvider.notifier)
            .findOrderHistoryPagination(
              page: 1,
              pageSize: 10,
              search: '',
              sortField: 'created_at',
              sortType: 'desc',
            );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode?.dispose();
    super.dispose();
  }

  void _closeSearchMode({bool clearText = false}) {
    if (_isSearchMode) {
      setState(() {
        _isSearchMode = false;
        if (clearText) {
          _searchController.clear();
        }
        _searchFocusNode?.unfocus();
      });
    }
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchMode = !_isSearchMode;
      if (_isSearchMode) {
        // Focus on search field when opening
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _searchFocusNode?.requestFocus();
        });
      } else {
        // Clear search and unfocus when closing
        _searchController.clear();
        _searchFocusNode?.unfocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () {
            // Close search when tapping on AppBar title
            if (_isSearchMode) {
              _closeSearchMode();
            }
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'รายการออเดอร์',
              style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        actions: [
          if (_isSearchMode)
            IconButton(
              icon: Icon(Iconsax.close_circle, size: 20.sp),
              onPressed: () => _closeSearchMode(clearText: true),
              tooltip: 'ปิด',
            )
          else
            IconButton(
              icon: Icon(Iconsax.search_normal_1_copy, size: 20.sp),
              onPressed: _toggleSearchMode,
              tooltip: 'ค้นหา',
            ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          // Close search when tapping outside
          if (_isSearchMode) {
            _closeSearchMode();
          }
        },
        child: Stack(
          children: [
            // Content
            CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Add spacing between AppBar and new orders carousel
                SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                // First row: New orders carousel
                const SliverToBoxAdapter(child: NewOrdersCarouselWidget()),
                // Second row: All orders list
                const OrderListWidget(),
              ],
            ),
            // Search field below AppBar (overlay)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  // Prevent closing when tapping on search field
                },
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: _isSearchMode
                      ? Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: StoreSearchBarWidget(
                            controller: _searchController,
                            hintText: 'ค้นหาออเดอร์...',
                            onSearchChanged: (value) {
                              // TODO: Implement search functionality
                              // You can filter orders here or call API
                            },
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
