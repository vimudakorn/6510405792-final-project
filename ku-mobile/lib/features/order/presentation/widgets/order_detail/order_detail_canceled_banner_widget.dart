import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Banner shown when order is canceled.
class OrderDetailCanceledBannerWidget extends StatelessWidget {
  final double horizontalPadding;

  const OrderDetailCanceledBannerWidget({
    super.key,
    required this.horizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalPadding, 12.h, horizontalPadding, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ร้านค้ายกเลิกคำสั่งซื้อ',
              style: AppText.bodyMedium(context).copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 15.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              'กรุณาสั่งซื้อใหม่หากต้องการลองอีกครั้ง',
              style: AppText.bodyMedium(context).copyWith(
                color: Colors.grey[700],
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
