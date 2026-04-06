import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_order_tracking_status_header_widget.dart';

/// Content when status is preparing: go to restaurant + store name + store address.
class RiderTrackingPreparingContentWidget extends StatelessWidget {
  final Order? detail;

  const RiderTrackingPreparingContentWidget({
    super.key,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RiderOrderTrackingStatusHeaderWidget(label: 'ไปยังร้านอาหาร'),
        SizedBox(height: 4.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 20.sp + 3.w),
            Expanded(
              child: Text(
                detail?.storeInfo?.storeName ?? '',
                style: AppText.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 20.sp + 3.w),
            Expanded(
              child: Text(
                detail?.storeInfo?.address ?? '',
                style: AppText.bodyMedium(context).copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
