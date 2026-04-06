import 'package:flutter/material.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_tracking_arrived_content_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_tracking_delivering_content_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_tracking_picking_up_content_widget.dart';
import 'package:mobile_app/features/order/presentation/widgets/rider_order_tracking/rider_tracking_preparing_content_widget.dart';

/// Dispatches to the appropriate status content widget based on [orderStatus].
class RiderTrackingStatusContentWidget extends StatelessWidget {
  final OrderStatus orderStatus;
  final Order? detail;

  const RiderTrackingStatusContentWidget({
    super.key,
    required this.orderStatus,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    switch (orderStatus) {
      case OrderStatus.preparing:
        return RiderTrackingPreparingContentWidget(detail: detail);
      case OrderStatus.pickingUp:
        return RiderTrackingPickingUpContentWidget(detail: detail);
      case OrderStatus.delivering:
        return RiderTrackingDeliveringContentWidget(detail: detail);
      case OrderStatus.arrived:
        return RiderTrackingArrivedContentWidget(detail: detail);
      default:
        return const SizedBox.shrink();
    }
  }
}
