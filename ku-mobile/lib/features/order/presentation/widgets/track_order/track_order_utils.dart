import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Returns current stage index 0..3, or -1 for canceled (all stages inactive).
/// Pickup stages: pending(0) -> preparing(1) -> pickingUp(2) -> completed(3)
int stageIndexForStatus(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
    case OrderStatus.finding:
      return 0;
    case OrderStatus.preparing:
      return 1;
    case OrderStatus.pickingUp:
    case OrderStatus.delivering:
      return 2;
    case OrderStatus.arrived:
    case OrderStatus.completed:
      return 3;
    case OrderStatus.canceled:
      return -1;
  }
}

/// Display description for current order status.
/// [orderType] when pickup: pickingUp shows "Waiting for customer to pick up"
String statusDescription(OrderStatus status, [TransportType? orderType]) {
  if (orderType == TransportType.pickup &&
      status == OrderStatus.pickingUp) {
    return 'สามารถมารับอาหารได้ที่ร้านแล้ว';
  }
  switch (status) {
    case OrderStatus.pending:
      return 'กำลังดำเนินการ...';
    case OrderStatus.finding:
      return 'กำลังค้นหาคนขับให้กับคุณ...';
    case OrderStatus.preparing:
    case OrderStatus.pickingUp:
    case OrderStatus.delivering:
    case OrderStatus.arrived:
    case OrderStatus.completed:
    case OrderStatus.canceled:
      return 'กำลังดำเนินการ...';
  }
}
