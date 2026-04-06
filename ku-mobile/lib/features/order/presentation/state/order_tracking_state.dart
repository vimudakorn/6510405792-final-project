import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Immutable state for order tracking (socket: joined room, detail, status, error).
class OrderTrackingState {
  const OrderTrackingState({
    this.detail,
    this.status,
    this.joinedRoom = false,
    this.error,
  });

  final Order? detail;
  final OrderStatus? status;
  final bool joinedRoom;
  final String? error;

  OrderTrackingState copyWith({
    Order? detail,
    OrderStatus? status,
    bool? joinedRoom,
    String? error,
  }) {
    return OrderTrackingState(
      detail: detail ?? this.detail,
      status: status ?? this.status,
      joinedRoom: joinedRoom ?? this.joinedRoom,
      error: error,
    );
  }
}
