import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/core/utils/order_utils.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// Grey bar showing order code and date.
class StoreOrderDetailHeaderWidget extends StatelessWidget {
  const StoreOrderDetailHeaderWidget({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      color: Colors.grey[200],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            OrderUtils.formatOrderCode(order.orderId, order.orderedAt),
            style: AppText.bodyLarge(context).copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 13.sp,
            ),
          ),
          Text(
            DateTimeUtils.formatOrderLocalDateTime(order.orderedAt),
            style: AppText.bodySmall(context).copyWith(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}
