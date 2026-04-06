import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// Row showing order type (delivery / pickup).
class StoreOrderDetailOrderTypeRowWidget extends StatelessWidget {
  const StoreOrderDetailOrderTypeRowWidget({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            order.orderType.displayText,
            style: AppText.bodyMedium(
              context,
            ).copyWith(fontWeight: FontWeight.w600, fontSize: 16.sp),
          ),
        ],
      ),
    );
  }
}
