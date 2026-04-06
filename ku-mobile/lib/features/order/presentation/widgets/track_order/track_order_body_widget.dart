import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/state/order_tracking_state.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_default_layout_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_delivering_layout_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/track_order/track_order_pickup_layout_widget.dart';

/// Handles error, loading, and layout routing for track order.
class TrackOrderBodyWidget extends StatelessWidget {
  const TrackOrderBodyWidget({
    super.key,
    required this.orderId,
    required this.state,
  });

  final String orderId;
  final OrderTrackingState state;

  @override
  Widget build(BuildContext context) {
    if (state.error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48.sp, color: AppColors.error),
              SizedBox(height: 16.h),
              Text(state.error!, style: AppText.bodyLarge(context)),
              SizedBox(height: 24.h),
              OutlinedButton(
                onPressed: () => GoRouter.of(context).pop(),
                child: const Text('กลับ'),
              ),
            ],
          ),
        ),
      );
    }

    if (!state.joinedRoom) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 16.h),
            Text(
              'กำลังเชื่อมต่อ...',
              style: AppText.bodyMedium(context).copyWith(color: Colors.grey[700]),
            ),
          ],
        ),
      );
    }

    final detail = state.detail;
    final status = state.status;

    if (detail == null && status == null) {
      return Center(
        child: Text(
          'รอข้อมูลออเดอร์',
          style: AppText.bodyMedium(context).copyWith(color: Colors.grey[700]),
        ),
      );
    }

    final orderStatus = status ?? detail?.status ?? OrderStatus.pending;
    final orderType = detail?.orderType ?? TransportType.delivery;

    final showDeliveryMapLayout =
        orderStatus == OrderStatus.delivering ||
        orderStatus == OrderStatus.arrived;
    if (showDeliveryMapLayout && orderType == TransportType.delivery) {
      return TrackOrderDeliveringLayoutWidget(
        orderId: orderId,
        detail: detail,
        orderStatus: orderStatus,
      );
    }

    if (orderType == TransportType.pickup && detail != null) {
      return TrackOrderPickupLayoutWidget(
        orderId: orderId,
        detail: detail,
        orderStatus: orderStatus,
      );
    }

    return TrackOrderDefaultLayoutWidget(
      detail: detail,
      orderId: orderId,
      orderStatus: orderStatus,
    );
  }
}
