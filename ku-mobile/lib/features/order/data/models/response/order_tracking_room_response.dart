import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_tracking_room_response.freezed.dart';

/// Order tracking room response model for joined_room and left_room events
@freezed
class OrderTrackingRoomResponse with _$OrderTrackingRoomResponse {
  const factory OrderTrackingRoomResponse({
    required int orderId,
    required String message,
  }) = _OrderTrackingRoomResponse;

  const OrderTrackingRoomResponse._();

  factory OrderTrackingRoomResponse.fromJson(Map<String, dynamic> json) {
    return OrderTrackingRoomResponse(
      orderId: json['order_id'] as int,
      message: json['message'] as String,
    );
  }
}
