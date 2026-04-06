import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// Grand total row (รวมทั้งหมด = ค่าอาหาร + ค่าส่ง). Used as the fixed bar on
/// [StoreOrderDetailPage] and inside the scroll on [RiderOrderDetailPage]
/// ([subtle] omits top border and uses lighter, non-primary typography).
class StoreOrderDetailTotalRowWidget extends StatelessWidget {
  const StoreOrderDetailTotalRowWidget({
    super.key,
    required this.order,
    this.subtle = false,
  });

  final Order order;

  /// No top border; neutral color and lighter weight (e.g. rider detail in scroll).
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final foodTotal = (order.items ?? []).fold<double>(
      0,
      (sum, item) => sum + item.priceAtPurchase * item.quantity,
    );
    final total = foodTotal + order.transportPrice;
    final labelStyle = subtle
        ? AppText.bodyMedium(context).copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 14.sp,
            color: AppText.secondaryTextColor(context),
          )
        : AppText.bodyMedium(context).copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
            color: AppColors.primary,
          );
    final amountStyle = subtle
        ? AppText.bodyMedium(context).copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 15.sp,
            color: AppText.primaryTextColor(context),
          )
        : AppText.bodyMedium(context).copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
            color: AppColors.primary,
          );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: subtle
            ? null
            : Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('รวมทั้งหมด', style: labelStyle),
          Text(
            '${formatCurrency(total, showCurrencySymbol: false)} บาท',
            style: amountStyle,
          ),
        ],
      ),
    );
  }
}
