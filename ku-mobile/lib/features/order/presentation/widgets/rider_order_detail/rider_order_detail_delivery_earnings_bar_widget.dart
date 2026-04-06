import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// Bottom bar: rider earnings from delivery fee ([Order.transportPrice]).
class RiderOrderDetailDeliveryEarningsBarWidget extends StatelessWidget {
  const RiderOrderDetailDeliveryEarningsBarWidget({
    super.key,
    required this.order,
  });

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'รายได้',
            style: AppText.bodyMedium(context).copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
              color: AppColors.primary,
            ),
          ),
          Text(
            '${formatCurrency(order.transportPrice, showCurrencySymbol: false)} บาท',
            style: AppText.bodyMedium(context).copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
