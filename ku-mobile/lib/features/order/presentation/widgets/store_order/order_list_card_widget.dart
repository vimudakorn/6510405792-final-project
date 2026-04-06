import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/presentation/widgets/store_order/order_status_badge_widget.dart';

class OrderListCardWidget extends StatelessWidget {
  final Order? order; // nullable - when null shows skeleton

  const OrderListCardWidget({
    super.key,
    this.order, // optional parameter
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSkeleton = order == null;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isSkeleton ? _buildSkeleton(context) : _buildContent(context),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final shimmerColors = AppShimmer.colors(context);
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: AppShimmer.pattern(
        context: context,
        pattern: ShimmerAnimationPattern.shimmerLtr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order ID skeleton
            Container(
              width: 120.w,
              height: 18.h,
              decoration: BoxDecoration(
                color: shimmerColors.skeleton,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 8.h),
            // Details skeleton
            Row(
              children: [
                Container(
                  width: 80.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  width: 100.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: shimmerColors.skeleton,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            // Price skeleton
            Container(
              width: 150.w,
              height: 18.h,
              decoration: BoxDecoration(
                color: shimmerColors.skeleton,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          context.push('/order/store/${order!.orderId}');
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Order ID and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ออเดอร์ #${order!.orderId}',
                    style: AppText.h6(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppText.primaryTextColor(context),
                    ),
                  ),
                  OrderStatusBadgeWidget(
                    status: order!.status,
                    orderType: order!.orderType,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              // Order Details Row
              Row(
                children: [
                  // Transport Type
                  Row(
                    children: [
                      Icon(
                        order!.orderType == TransportType.delivery
                            ? Icons.delivery_dining
                            : Icons.store,
                        size: 16.sp,
                        color: AppText.secondaryTextColor(context),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        order!.orderType == TransportType.delivery
                            ? 'จัดส่ง'
                            : 'รับเอง',
                        style: AppText.bodySmall(
                          context,
                        ).copyWith(color: AppText.secondaryTextColor(context)),
                      ),
                    ],
                  ),
                  SizedBox(width: 16.w),
                  // Order Date
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16.sp,
                        color: AppText.secondaryTextColor(context),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        DateTimeUtils.formatRelativeDate(order!.orderedAt),
                        style: AppText.bodySmall(
                          context,
                        ).copyWith(color: AppText.secondaryTextColor(context)),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              // Price Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'รวมทั้งหมด',
                    style: AppText.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppText.primaryTextColor(context),
                    ),
                  ),
                  Text(
                    formatCurrency(order!.totalPrice),
                    style: AppText.h5(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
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
