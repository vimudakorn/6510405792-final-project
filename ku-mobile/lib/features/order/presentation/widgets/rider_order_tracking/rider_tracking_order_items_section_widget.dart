import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// Order items list + totals (food total, delivery fee, grand total). Used when status is picking_up.
class RiderTrackingOrderItemsSectionWidget extends StatelessWidget {
  final Order? detail;

  const RiderTrackingOrderItemsSectionWidget({
    super.key,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(width: 20.sp + 3.w),
            Container(
              width: 11.sp,
              height: 11.sp,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[500],
              ),
            ),
            SizedBox(width: 4.w),
            Text(
              'รายการที่สั่ง',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
        ...(detail?.items ?? []).map((item) {
          final attr = item.snapshotMenuAttrValue?.trim() ?? '';
          return Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 20.sp + 20.w),
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey[400]!,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${item.quantity}',
                    style: AppText.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.snapshotMenuName,
                        style: AppText.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 15.sp,
                          color: Colors.grey[800],
                        ),
                      ),
                      if (attr.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            return SizedBox(
                              width: constraints.maxWidth * 0.72,
                              child: Text(
                                attr,
                                style: AppText.bodySmall(context).copyWith(
                                  color: Colors.grey[600],
                                  fontSize: 14.sp,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        SizedBox(height: 4.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(width: 20.sp + 20.w),
                Text(
                  'รวมค่าอาหารทั้งหมด',
                  style: AppText.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            Text(
              '${formatCurrency((detail?.items ?? []).fold<double>(0, (sum, item) => sum + item.priceAtPurchase * item.quantity), showCurrencySymbol: false)} บาท',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(width: 20.sp + 20.w),
                Text(
                  'ค่าจัดส่ง',
                  style: AppText.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            Text(
              '${formatCurrency(detail?.transportPrice ?? 0, showCurrencySymbol: false)} บาท',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(width: 25.sp),
                Text(
                  'รวมทั้งหมด',
                  style: AppText.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            Text(
              '${formatCurrency((detail?.items ?? []).fold<double>(0, (sum, item) => sum + item.priceAtPurchase * item.quantity) + (detail?.transportPrice ?? 0), showCurrencySymbol: false)} บาท',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
