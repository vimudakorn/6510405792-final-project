import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

part 'order_status_update_request.freezed.dart';

@freezed
class OrderStatusUpdateRequest with _$OrderStatusUpdateRequest {
  const factory OrderStatusUpdateRequest({
    required int orderId,
    required OrderStatus status,
    /// Sent as `behavior_event_code` when cancelling with a predefined reason.
    String? behaviorEventCode,
    /// Free-text reason; used with [cancelType] when "อื่นๆ" (no behavior code).
    String? comment,
    /// Sent as JSON `type`: `store` | `rider` when cancelling without behavior code.
    String? cancelType,
  }) = _OrderStatusUpdateRequest;

  const OrderStatusUpdateRequest._();

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'status': status.value};
    final code = behaviorEventCode;
    if (code != null && code.isNotEmpty) {
      map['behavior_event_code'] = code;
    }
    final c = comment;
    if (c != null && c.isNotEmpty) {
      map['comment'] = c;
    }
    final t = cancelType;
    if (t != null && t.isNotEmpty) {
      map['type'] = t;
    }
    return map;
  }
}

