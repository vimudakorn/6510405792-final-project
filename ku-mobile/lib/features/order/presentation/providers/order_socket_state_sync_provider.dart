import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/features/order/data/services/order_socket_handler.dart';
import 'package:mobile_app/features/order/presentation/controllers/new_orders_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_controller.dart';
import 'package:mobile_app/features/order/presentation/controllers/order_detail_controller.dart';
import 'package:mobile_app/features/order/presentation/providers/rider_active_order_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'order_socket_state_sync_provider.g.dart';

/// Subscribes once to order socket payloads and patches shared order state
/// ([orderControllerProvider], [newOrdersControllerProvider],
/// [orderDetailControllerProvider]); invalidates [riderActiveOrderProvider]
/// on tracking/status updates.
@Riverpod(keepAlive: true)
class OrderSocketStateSync extends _$OrderSocketStateSync {
  @override
  void build() {
    // Do not [ref.watch] order list providers here: socket callbacks run
    // asynchronously and call [ref.read]/[ref.invalidate]. Watching those
    // same providers would mark this notifier dirty when they update, then
    // Riverpod asserts: "Cannot use ref functions after the dependency..."

    final handler = di.sl<OrderSocketHandler>();
    handler.onOrderTracking((res) {
      ref
          .read(orderControllerProvider.notifier)
          .patchOrderFromSocketTracking(res);
      ref
          .read(newOrdersControllerProvider.notifier)
          .patchOrderFromSocketTracking(res);
      ref
          .read(orderDetailControllerProvider(res.orderId.toString()).notifier)
          .patchOrderFromSocketTracking(res);
      ref.invalidate(riderActiveOrderProvider);
    });
    handler.onOrderStatusUpdate((res) {
      if (kDebugMode) {
        debugPrint(
          'OrderSocketStateSync: order_status_update '
          'order_id=${res.orderId} status=${res.status.value}',
        );
      }
      ref
          .read(orderControllerProvider.notifier)
          .patchOrderFromSocketStatus(res);
      ref
          .read(newOrdersControllerProvider.notifier)
          .patchOrderFromSocketStatus(res);
      ref
          .read(orderDetailControllerProvider(res.orderId.toString()).notifier)
          .patchOrderFromSocketStatus(res);
      ref.invalidate(riderActiveOrderProvider);
    });
  }
}
