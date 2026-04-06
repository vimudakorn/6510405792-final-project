import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Displays current order status as bold text.
class TrackOrderStatusChipWidget extends StatelessWidget {
  final OrderStatus status;
  final TransportType? orderType;

  const TrackOrderStatusChipWidget({
    super.key,
    required this.status,
    this.orderType,
  });

  String get _displayText {
    if (orderType == TransportType.pickup &&
        status == OrderStatus.pickingUp) {
      return 'อาหารพร้อมแล้ว';
    }
    return status.displayText;
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _displayText,
      style: AppText.bodyMedium(context).copyWith(
        color: Colors.black,
        fontWeight: FontWeight.bold,
        fontSize: 20.sp,
      ),
    );
  }
}
