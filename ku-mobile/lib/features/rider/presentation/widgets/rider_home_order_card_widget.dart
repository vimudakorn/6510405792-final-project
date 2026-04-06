import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Order row for rider home — layout aligned with order history card but
/// vertical-only outer padding so it fits inside rider home scroll padding.
class RiderHomeOrderCardWidget extends StatelessWidget {
  final Order? order;

  const RiderHomeOrderCardWidget({super.key, this.order});

  @override
  Widget build(BuildContext context) {
    final isSkeleton = order == null;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isSkeleton ? _buildSkeleton(context) : _buildContent(context),
          SizedBox(height: 12.h),
          Divider(height: 1, thickness: 1, color: dividerColor),
        ],
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final shimmerColors = AppShimmer.colors(context);
    return AppShimmer.pattern(
      context: context,
      pattern: ShimmerAnimationPattern.shimmerLtr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: shimmerColors.skeleton,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 100.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  width: 140.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  width: 120.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  width: 80.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 70.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: shimmerColors.skeleton,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 4.h),
              Container(
                width: 90.w,
                height: 12.h,
                decoration: BoxDecoration(
                  color: shimmerColors.skeleton,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Leading visual: in-progress, completed, or failed (canceled).
  static (IconData icon, Color color) _leadingIconForStatus(
    OrderStatus status,
  ) {
    switch (status) {
      case OrderStatus.completed:
        return (Icons.check_circle_rounded, AppColors.success);
      case OrderStatus.canceled:
        return (Icons.cancel_rounded, AppColors.error);
      case OrderStatus.pending:
      case OrderStatus.finding:
      case OrderStatus.preparing:
      case OrderStatus.pickingUp:
      case OrderStatus.delivering:
      case OrderStatus.arrived:
        return (Icons.pending_actions_rounded, AppColors.info);
    }
  }

  Widget _buildContent(BuildContext context) {
    final o = order!;
    final status = o.status;
    final isCompletedOrCancelled =
        status == OrderStatus.completed || status == OrderStatus.canceled;
    final (leadingIcon, leadingColor) = _leadingIconForStatus(status);

    final double displayGrandTotal;
    if (o.items != null && o.items!.isNotEmpty) {
      displayGrandTotal = o.totalPrice;
    } else {
      final base = o.subTotal ?? o.totalPrice;
      displayGrandTotal = o.orderType == TransportType.pickup
          ? base
          : base + o.transportPrice;
    }

    const pickupBlue = Color.fromARGB(255, 20, 94, 169);
    final customerOrPickupText = o.orderType == TransportType.pickup
        ? 'สั่งแล้วรับเลย'
        : (o.customerInfo?.customerFullName ?? o.shippingInfo ?? '-');
    final statusColor = status == OrderStatus.completed
        ? AppColors.primary
        : status.displayColor;
    final statusText = status == OrderStatus.completed
        ? (o.orderType == TransportType.delivery
              ? 'จัดส่งเรียบร้อยแล้ว'
              : 'รับอาหารเรียบร้อยแล้ว')
        : (status == OrderStatus.pickingUp &&
                  o.orderType == TransportType.pickup
              ? 'อาหารพร้อมแล้ว'
              : status.displayText);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (isCompletedOrCancelled) {
            context.push('/order/rider/${o.orderId}');
          } else {
            context.push('/order/${o.orderId}/track');
          }
        },
        borderRadius: BorderRadius.circular(12.r),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 44.w,
                  height: 44.w,
                  child: Center(
                    child: Icon(leadingIcon, size: 28.sp, color: leadingColor),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateTimeUtils.formatOrderHistoryDate(o.orderedAt),
                      style: AppText.bodySmall(
                        context,
                      ).copyWith(color: AppText.secondaryTextColor(context)),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16.sp,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            o.storeName ?? 'ร้านค้า',
                            style: AppText.bodySmall(context).copyWith(
                              color: AppText.primaryTextColor(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(
                          o.orderType == TransportType.pickup
                              ? Icons.store
                              : Icons.location_on,
                          size: 16.sp,
                          color: o.orderType == TransportType.pickup
                              ? pickupBlue
                              : AppColors.primary,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            customerOrPickupText,
                            style: AppText.bodySmall(context).copyWith(
                              color: o.orderType == TransportType.pickup
                                  ? pickupBlue
                                  : AppText.primaryTextColor(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      statusText,
                      style: AppText.bodySmall(context).copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatCurrency(displayGrandTotal),
                    style: AppText.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppText.primaryTextColor(context),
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
