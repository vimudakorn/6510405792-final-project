import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_order_tracking_status_header_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_tracking_order_items_section_widget.dart';

/// Content when status is arrived: confirm delivery + customer address (single line, ellipsis).
class RiderTrackingArrivedContentWidget extends StatelessWidget {
  final Order? detail;

  const RiderTrackingArrivedContentWidget({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RiderOrderTrackingStatusHeaderWidget(label: 'ยืนยันการจัดส่ง'),
        SizedBox(height: 4.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 20.sp + 3.w),
            Expanded(
              child: Text(
                'ตรวจสอบออเดอร์ก่อนส่งมอบ',
                style: AppText.bodyMedium(
                  context,
                ).copyWith(fontWeight: FontWeight.bold, fontSize: 18.sp),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        RiderTrackingOrderItemsSectionWidget(detail: detail),
      ],
    );
  }
}
