import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_history/order_history_card_widget.dart';

class OrderHistoryListWidget extends ConsumerStatefulWidget {
  const OrderHistoryListWidget({
    super.key,
    this.showReorderButton = true,
    this.orderTapRouteBuilder,
  });

  final bool showReorderButton;
  final String Function(Order order)? orderTapRouteBuilder;

  @override
  ConsumerState<OrderHistoryListWidget> createState() =>
      _OrderHistoryListWidgetState();
}

class _OrderHistoryListWidgetState extends ConsumerState<OrderHistoryListWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required when using AutomaticKeepAliveClientMixin
    final orderState = ref.watch(orderControllerProvider);

    return orderState.when(
      data: (state) {
        final orders = state.orders;
        if (orders.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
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
                      style: AppText.bodyMedium(
                        context,
                      ).copyWith(color: AppText.secondaryTextColor(context)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SliverList(
          key: const ValueKey('order_history_list'),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index == orders.length) {
                return state.isLoadingMore
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : const SizedBox.shrink();
              }
              final order = orders[index];
              return OrderHistoryCardWidget(
                order: order,
                showReorderButton: widget.showReorderButton,
                orderTapRouteBuilder: widget.orderTapRouteBuilder,
              );
            },
            childCount:
                orders.length + (state.hasMore || state.isLoadingMore ? 1 : 0),
          ),
        );
      },
      loading: () {
        return SliverList(
          key: const ValueKey('order_history_list_loading'),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return const OrderHistoryCardWidget();
            },
            childCount: 6, // Show 6 loading cards
          ),
        );
      },
      error: (error, stackTrace) {
        return SliverToBoxAdapter(
          child: Padding(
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
        );
      },
    );
  }
}
