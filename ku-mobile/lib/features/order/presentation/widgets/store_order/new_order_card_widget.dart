import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/controllers/new_orders_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_controller.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_cancel/store_rider_order_cancel_bottom_sheet.dart';
// import 'package:mobile_app/features/order/presentation/widgets/order_status_badge_widget.dart';

class NewOrderCardWidget extends ConsumerWidget {
  final Order order;

  const NewOrderCardWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const double horizontalPadding = 16.0;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      elevation: 2,
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      margin: const EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: InkWell(
        onTap: () {
          context.push('/order/store/${order.orderId}');
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Order ID and Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ออเดอร์ #${order.orderId}',
                    style: AppText.h6(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppText.primaryTextColor(context),
                    ),
                  ),
                  Text(
                    DateTimeUtils.formatRelativeDate(order.orderedAt),
                    style: AppText.bodySmall(
                      context,
                    ).copyWith(color: AppText.secondaryTextColor(context)),
                  ),
                  // OrderStatusBadgeWidget(status: order.status),
                ],
              ),
              SizedBox(height: 8.h),
              // Total Price
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'รวม',
                    style: AppText.bodySmall(
                      context,
                    ).copyWith(color: AppText.secondaryTextColor(context)),
                  ),
                  Text(
                    formatCurrency(order.totalPrice),
                    style: AppText.h6(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              // Action buttons at bottom right
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Reject button
                  SizedBox(
                    width: 75.w,
                    height: 22.h,
                    child: OutlinedButton(
                      onPressed: () async {
                        await showStoreRiderOrderCancelBottomSheet(
                          context: context,
                          orderId: order.orderId,
                          actorType: OrderCancelActorType.store,
                          onSuccess: () {
                            if (!context.mounted) return;
                            ref
                                .read(newOrdersControllerProvider.notifier)
                                .removeNewOrderIfPresent(
                                  order.orderId,
                                );
                          },
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(color: AppColors.error, width: 1),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'ปฏิเสธ',
                        style: AppText.labelSmall(context).copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  // Accept button
                  SizedBox(
                    width: 75.w,
                    height: 22.h,
                    child: ElevatedButton(
                      onPressed: () async {
                        final nextStatus = order.orderType == TransportType.pickup
                            ? OrderStatus.preparing
                            : OrderStatus.finding;
                        final ok = await ref
                            .read(orderControllerProvider.notifier)
                            .updateOrderStatus(
                              orderId: order.orderId,
                              status: nextStatus,
                            );
                        if (!context.mounted) return;
                        if (!ok) return;
                        ref
                            .read(newOrdersControllerProvider.notifier)
                            .removeNewOrderIfPresent(order.orderId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'รับ',
                        style: AppText.labelSmall(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
