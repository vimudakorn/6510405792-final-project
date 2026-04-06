import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/utils/order_reorder_helper.dart';

class OrderHistoryCardWidget extends ConsumerStatefulWidget {
  final Order? order; // nullable - when null shows skeleton
  final bool showReorderButton;
  final String Function(Order order)? orderTapRouteBuilder;

  const OrderHistoryCardWidget({
    super.key,
    this.order, // optional parameter
    this.showReorderButton = true,
    this.orderTapRouteBuilder,
  });

  @override
  ConsumerState<OrderHistoryCardWidget> createState() =>
      _OrderHistoryCardWidgetState();
}

class _OrderHistoryCardWidgetState extends ConsumerState<OrderHistoryCardWidget> {
  bool _isReordering = false;

  @override
  Widget build(BuildContext context) {
    final isSkeleton = widget.order == null;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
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
          // Column 1: Icon placeholder
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: shimmerColors.skeleton,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          SizedBox(width: 12.w),
          // Column 2: Center content placeholders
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
          // Column 3: Price placeholder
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

  Widget _buildContent(BuildContext context) {
    final o = widget.order!;
    final status = o.status;
    final isCompletedOrCancelled =
        status == OrderStatus.completed || status == OrderStatus.canceled;
    // List API: `totalPrice` is usually items subtotal; add delivery fee for delivery.
    // Detail/socket rows: `totalPrice` already includes transport (see OrderHistoryDetailResponse.toEntity).
    final double displayGrandTotal;
    if (o.items != null && o.items!.isNotEmpty) {
      displayGrandTotal = o.totalPrice;
    } else {
      final base = o.subTotal ?? o.totalPrice;
      displayGrandTotal = o.orderType == TransportType.pickup
          ? base
          : base + o.transportPrice;
    }
    const pickupBlue = Color.fromARGB(
      255,
      20,
      94,
      169,
    ); // slightly darker than AppColors.info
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
          if (_isReordering) return;
          final customRoute = widget.orderTapRouteBuilder?.call(o);
          if (customRoute != null && customRoute.isNotEmpty) {
            context.push(customRoute);
            return;
          }
          if (isCompletedOrCancelled) {
            context.push('/order/${o.orderId}');
          } else {
            context.push('/order/${o.orderId}/track');
          }
        },
        borderRadius: BorderRadius.circular(12.r),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Column 1: Food icon
              Align(
                alignment: Alignment.topCenter,
                child: Image.asset(
                  'assets/icons/food-order-icon.png',
                  width: 44.w,
                  height: 44.w,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 12.w),
              // Column 2: Date, store, customer/pickup, status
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
              // Column 3: Price and reorder
              if (!isCompletedOrCancelled)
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
                )
              else
                SizedBox(
                  height: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatCurrency(displayGrandTotal),
                        style: AppText.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppText.primaryTextColor(context),
                        ),
                      ),
                      if (widget.showReorderButton)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _isReordering ? null : _onReorderTap,
                            borderRadius: BorderRadius.circular(25.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _isReordering
                                        ? 'กำลังเพิ่ม...'
                                        : 'สั่งอีกครั้ง',
                                    style: AppText.bodySmall(context).copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  if (_isReordering)
                                    SizedBox(
                                      width: 14.w,
                                      height: 14.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    )
                                  else
                                    Icon(
                                      Icons.chevron_right,
                                      size: 18.sp,
                                      color: AppColors.primary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onReorderTap() async {
    final o = widget.order;
    if (o == null || _isReordering) return;

    setState(() => _isReordering = true);
    try {
      final result = await OrderReorderHelper.reorder(
        context: context,
        ref: ref,
        order: o,
      );
      if (!mounted) return;
      final shouldShowMessage =
          result.status != OrderReorderStatus.successAll &&
          result.status != OrderReorderStatus.successPartial;
      if (shouldShowMessage) {
        _showSnackBar(result.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isReordering = false);
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}
