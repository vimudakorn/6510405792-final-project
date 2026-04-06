import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_order_tracking_status_header_widget.dart';

/// Content when status is delivering: delivering food to customer + customer address (single line, ellipsis).
class RiderTrackingDeliveringContentWidget extends StatelessWidget {
  final Order? detail;

  const RiderTrackingDeliveringContentWidget({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RiderOrderTrackingStatusHeaderWidget(label: 'จัดส่งอาหารให้กับลูกค้า'),
        SizedBox(height: 4.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 20.sp + 3.w),
            Expanded(
              child: Text(
                'ไปยัง ${detail?.customerInfo?.shippingAddressName ?? detail?.customerInfo?.shippingAddress}',
                style: AppText.bodyMedium(
                  context,
                ).copyWith(fontWeight: FontWeight.bold, fontSize: 18.sp),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
                detail?.customerInfo?.shippingAddress ?? '',
                style: AppText.bodyMedium(
                  context,
                ).copyWith(color: Colors.grey[700]),
              ),
            ),
          ],
        ),
        if ((detail?.customerInfo?.shippingAddressNote ?? '').trim().isNotEmpty) ...[
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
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
              SizedBox(width: 8.w),
              Text(
                'Note',
                style: AppText.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: Colors.grey[900],
                ),
              ),
            ],
          ),
          Row(
            children: [
              SizedBox(width: 20.sp + 3.w + 11.sp + 8.w),
              Expanded(
                child: Text(
                  detail?.customerInfo?.shippingAddressNote ?? '',
                  style: AppText.bodyMedium(
                    context,
                  ).copyWith(color: Colors.grey[700], fontSize: 15.sp),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
