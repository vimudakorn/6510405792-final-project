import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Header bar: "Order" | KUF-YYMMDD-000000001 (full width)
class OrderDetailHeaderBarWidget extends StatelessWidget {
  final String orderCode;

  const OrderDetailHeaderBarWidget({super.key, required this.orderCode});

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
            'คำสั่งซื้อ',
            style: AppText.bodyLarge(context).copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 13.sp,
            ),
          ),
          Text(
            orderCode,
            style: AppText.bodyLarge(context).copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }
}
