import 'package:mobile_app/features/order/domain/entities/job_offer_expiry.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// State for rider finding socket (join/leave rider pool + job offers from socket only).
class RiderFindingSocketState {
  const RiderFindingSocketState({
    this.offeredOrders = const [],
    this.pendingJobOffers = const {},
    this.riderPoolJoinError,
  });

  /// Orders offered to this rider via job_offer event only (cleared when entering "พร้อมรับงาน").
  final List<Order> offeredOrders;

  /// Order IDs offered with their expiry (from job_offer event).
  final Map<int, JobOfferExpiry> pendingJobOffers;

  /// Set when server emits `rider_ready_error` (join rider pool failed).
  final String? riderPoolJoinError;

  RiderFindingSocketState copyWith({
    List<Order>? offeredOrders,
    Map<int, JobOfferExpiry>? pendingJobOffers,
    String? riderPoolJoinError,
    bool clearRiderPoolJoinError = false,
  }) {
    return RiderFindingSocketState(
      offeredOrders: offeredOrders ?? this.offeredOrders,
      pendingJobOffers: pendingJobOffers ?? this.pendingJobOffers,
      riderPoolJoinError: clearRiderPoolJoinError
          ? null
          : (riderPoolJoinError ?? this.riderPoolJoinError),
    );
  }

  /// True if we have an offer for [orderId] and it has expired (now >= expires_at_unix).
  bool isOfferExpired(int orderId) {
    final offer = pendingJobOffers[orderId];
    if (offer == null) return false;
    final nowUnix = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return nowUnix >= offer.expiresAtUnix;
  }
}
