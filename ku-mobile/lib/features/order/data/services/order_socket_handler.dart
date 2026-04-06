import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_with_job_offer_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_tracking_room_response.dart';

/// Abstract interface for order-related socket event handling
abstract class OrderSocketHandler {
  /// Join an order room to receive tracking updates
  void joinOrderRoom(int orderId);

  /// Leave an order room
  void leaveOrderRoom(int orderId);

  /// Re-join all order rooms that were joined before (e.g. after socket reconnect).
  void rejoinPendingOrderRooms();

  /// Listen to order tracking updates
  /// Callback receives [OrderHistoryDetailResponse] model
  void onOrderTracking(void Function(OrderHistoryDetailResponse) callback);

  /// Listen to order status updates
  /// Callback receives [OrderStatusResponse] model
  void onOrderStatusUpdate(void Function(OrderStatusResponse) callback);

  /// Listen to joined room events
  /// Callback receives [OrderTrackingRoomResponse] model
  void onJoinedRoom(void Function(OrderTrackingRoomResponse) callback);

  /// Listen to left room events
  /// Callback receives [OrderTrackingRoomResponse] model
  void onLeftRoom(void Function(OrderTrackingRoomResponse) callback);

  /// Listen to job_offer events (rider: order offered with expires_at_unix, expires_in_seconds)
  void onJobOffer(void Function(OrderHistoryWithJobOfferResponse) callback);

  /// Server rejected rider pool join after `rider_ready` (`rider_ready_error`).
  void onRiderReadyError(void Function(String? message) callback);

  /// Fired after any order-scoped socket payload is handled for [orderId]:
  /// `order_tracking`, `order_status_update`, `joined_room`, `left_room`,
  /// or `job_offer`. Use to refresh all app state tied to that order.
  void onOrderScopedEvent(void Function(int orderId) callback);

  /// Remove all listeners
  void dispose();
}
