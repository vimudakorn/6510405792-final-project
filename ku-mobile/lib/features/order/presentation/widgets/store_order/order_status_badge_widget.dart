import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Shared widget for displaying order status badge
class OrderStatusBadgeWidget extends StatelessWidget {
  const OrderStatusBadgeWidget({
    super.key,
    required this.status,
    this.orderType,
  });

  final OrderStatus status;
  final TransportType? orderType;

  @override
  Widget build(BuildContext context) {
    final displayColor = status.displayColor;
    final isPickup = orderType == TransportType.pickup;
    final displayText = status == OrderStatus.pickingUp && isPickup
        ? 'รอลูกค้ามารับอาหาร'
        : status.displayText;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: displayColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: displayColor.withOpacity(0.5), width: 1),
      ),
      child: Text(
        displayText,
        style: AppText.labelSmall(
          context,
        ).copyWith(color: displayColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
