import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/cupertino_picker_modal.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_controller.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order/order_list_card_widget.dart';

/// Provider for selected order status filter
final selectedOrderStatusProvider = StateProvider<OrderStatus?>((ref) => null);

/// Provider for selected order type filter
final selectedOrderTypeProvider = StateProvider<TransportType?>((ref) => null);

class OrderListWidget extends ConsumerStatefulWidget {
  const OrderListWidget({super.key});

  @override
  ConsumerState<OrderListWidget> createState() => _OrderListWidgetState();
}

class _OrderListWidgetState extends ConsumerState<OrderListWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required when using AutomaticKeepAliveClientMixin
    final orderState = ref.watch(orderControllerProvider);
    final selectedStatus = ref.watch(selectedOrderStatusProvider);
    final selectedOrderType = ref.watch(selectedOrderTypeProvider);

    return orderState.when(
      data: (state) {
        // Filter orders by selected status and order type
        var filteredOrders = state.orders;

        if (selectedStatus != null) {
          filteredOrders = filteredOrders
              .where((order) => order.status == selectedStatus)
              .toList();
        }

        if (selectedOrderType != null) {
          filteredOrders = filteredOrders
              .where((order) => order.orderType == selectedOrderType)
              .toList();
        }

        if (filteredOrders.isEmpty) {
          return SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 16.w,
                    right: 16.w,
                    top: 16.h,
                    bottom: 0,
                  ),
                  child: Text(
                    'รายการสั่งซื้อ',
                    style: AppText.h5(
                      context,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                // Status filter row (separate to avoid rebuild)
                _buildStatusFilterRow(context, ref, selectedStatus),
                // Order type selector row
                _buildOrderTypeSelectorRow(context, ref, selectedOrderType),
                Padding(
                  padding: EdgeInsets.all(32.h),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64.sp,
                          color: AppText.secondaryTextColor(context),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'ไม่มีรายการออเดอร์',
                          style: AppText.bodyMedium(context).copyWith(
                            color: AppText.secondaryTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Return multiple slivers by wrapping in a widget that can contain them
        // We'll use a custom approach to maintain scroll position
        return _OrderListSlivers(
          header: Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              top: 16.h,
              bottom: 0,
            ),
            child: Text(
              'รายการสั่งซื้อ',
              style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          filterRow: _buildStatusFilterRow(context, ref, selectedStatus),
          orderTypeRow: _buildOrderTypeSelectorRow(
            context,
            ref,
            selectedOrderType,
          ),
          orders: filteredOrders,
        );
      },
      loading: () {
        final selectedStatus = ref.watch(selectedOrderStatusProvider);
        return _OrderListSlivers(
          header: Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              top: 16.h,
              bottom: 0,
            ),
            child: Text(
              'รายการสั่งซื้อ',
              style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          filterRow: _buildStatusFilterRow(context, ref, selectedStatus),
          orderTypeRow: _buildOrderTypeSelectorRow(
            context,
            ref,
            ref.watch(selectedOrderTypeProvider),
          ),
          orders: null, // null means loading
        );
      },
      error: (error, stackTrace) {
        final selectedStatus = ref.watch(selectedOrderStatusProvider);
        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  top: 16.h,
                  bottom: 0,
                ),
                child: Text(
                  'รายการสั่งซื้อ',
                  style: AppText.h6(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              // Status filter row
              _buildStatusFilterRow(context, ref, selectedStatus),
              // Order type selector row
              _buildOrderTypeSelectorRow(
                context,
                ref,
                ref.watch(selectedOrderTypeProvider),
              ),
              Padding(
                padding: EdgeInsets.all(32.h),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64.sp,
                        color: AppText.secondaryTextColor(context),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'เกิดข้อผิดพลาดในการโหลดข้อมูล',
                        style: AppText.bodyMedium(
                          context,
                        ).copyWith(color: AppText.secondaryTextColor(context)),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        error.toString(),
                        style: AppText.bodySmall(
                          context,
                        ).copyWith(color: AppText.secondaryTextColor(context)),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build status filter row with selectable chips
  Widget _buildStatusFilterRow(
    BuildContext context,
    WidgetRef ref,
    OrderStatus? selectedStatus,
  ) {
    final allStatuses = ['ทั้งหมด', ...OrderStatus.values];
    final statusCount = allStatuses.length;

    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        children: allStatuses.asMap().entries.map((entry) {
          final index = entry.key;
          final isFirst = index == 0;
          final isLast = index == statusCount - 1;
          final isAllOption = index == 0;

          return Padding(
            padding: EdgeInsets.only(
              left: isFirst ? 16.w : 0,
              right: isLast ? 16.w : 8.w,
            ),
            child: FilterChip(
              label: Text(
                isAllOption
                    ? 'ทั้งหมด'
                    : OrderStatus.values[index - 1].displayText,
              ),
              selected: isAllOption
                  ? selectedStatus == null
                  : selectedStatus == OrderStatus.values[index - 1],
              onSelected: (selected) {
                ref.read(selectedOrderStatusProvider.notifier).state =
                    isAllOption ? null : OrderStatus.values[index - 1];
              },
              selectedColor: isAllOption
                  ? Theme.of(context).primaryColor.withOpacity(0.2)
                  : OrderStatus.values[index - 1].displayColor.withOpacity(0.2),
              checkmarkColor: isAllOption
                  ? Theme.of(context).primaryColor
                  : OrderStatus.values[index - 1].displayColor,
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Build order type selector row with Cupertino Picker Modal
  Widget _buildOrderTypeSelectorRow(
    BuildContext context,
    WidgetRef ref,
    TransportType? selectedOrderType,
  ) {
    final orderTypeOptions = ['ทั้งหมด', 'จัดส่ง', 'รับเอง'];
    final selectedIndex = selectedOrderType == null
        ? 0
        : selectedOrderType == TransportType.delivery
        ? 1
        : 2;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: InkWell(
        onTap: () {
          TransportType? tempSelectedType = selectedOrderType;

          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            useRootNavigator: true,
            useSafeArea: true,
            isDismissible: true,
            builder: (context) => CupertinoPickerModal(
              title: 'เลือกประเภทการสั่งซื้อ',
              options: orderTypeOptions,
              selectedIndex: selectedIndex,
              onSelectedItemChanged: (index) {
                if (index == 0) {
                  tempSelectedType = null;
                } else if (index == 1) {
                  tempSelectedType = TransportType.delivery;
                } else {
                  tempSelectedType = TransportType.pickup;
                }
              },
              onConfirm: () {
                ref.read(selectedOrderTypeProvider.notifier).state =
                    tempSelectedType;
                Navigator.pop(context);
              },
            ),
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            border: Border.all(
              color: AppText.secondaryTextColor(context).withOpacity(0.3),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                orderTypeOptions[selectedIndex],
                style: AppText.bodyMedium(context),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.keyboard_arrow_down,
                color: AppText.secondaryTextColor(context),
                size: 18.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget that returns a sliver list with header and filter row
/// Uses stable key to preserve scroll position when filter changes
class _OrderListSlivers extends StatelessWidget {
  final Widget header;
  final Widget filterRow;
  final Widget orderTypeRow;
  final List<Order>? orders; // null means loading

  const _OrderListSlivers({
    required this.header,
    required this.filterRow,
    required this.orderTypeRow,
    this.orders,
  });

  @override
  Widget build(BuildContext context) {
    // Since we can't return multiple slivers directly, we use SliverList
    // with a builder that includes header and filter at index 0
    if (orders == null) {
      // Loading state
      return SliverList(
        key: const ValueKey('order_list_loading'),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [header, filterRow, orderTypeRow],
              );
            }
            return const OrderListCardWidget();
          },
          childCount: 6, // 1 for header+filter, 5 for loading cards
        ),
      );
    }

    // Data state - use stable key to preserve scroll position
    return SliverList(
      key: const ValueKey('order_list'),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [header, filterRow, orderTypeRow],
            );
          }
          final order = orders![index - 1];
          return OrderListCardWidget(order: order);
        },
        childCount: orders!.length + 1, // +1 for header+filter
      ),
    );
  }
}
