import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Status text color, darker than background.
Color _statusTextColor(Color statusColor) {
  return Color.lerp(statusColor, Colors.black, 0.25) ?? statusColor;
}

/// Returns display text and description for store order detail (pickup-specific for pickingUp).
(String, String) _statusDisplay(Order order) {
  final status = order.status;
  final isPickup = order.orderType == TransportType.pickup;
  if (status == OrderStatus.pickingUp && isPickup) {
    return ('รอลูกค้ามารับอาหาร', 'อาหารพร้อมแล้ว รอลูกค้ามารับที่ร้าน');
  }
  return (status.displayText, status.statusDescription);
}

/// Displays order status and description.
class StoreOrderDetailStatusSectionWidget extends StatelessWidget {
  const StoreOrderDetailStatusSectionWidget({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final (displayText, description) = _statusDisplay(order);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(
              displayText,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 16.sp,
                color: _statusTextColor(status.displayColor),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          SizedBox(
            width: double.infinity,
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: AppText.bodySmall(
                context,
              ).copyWith(color: Colors.grey[700], fontSize: 13.sp),
            ),
          ),
        ],
      ),
    );
  }
}
