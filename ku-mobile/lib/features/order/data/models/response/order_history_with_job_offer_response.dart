import 'package:mobile_app/features/order/data/models/response/job_offer_expiry_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_response.dart';
import 'package:mobile_app/features/order/domain/entities/job_offer_expiry.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// Order history plus job_offer expiry (WebSocket event job_offer).
/// Matches backend [OrderHistoryWithJobOfferResponse].
class OrderHistoryWithJobOfferResponse {
  OrderHistoryWithJobOfferResponse({
    required this.orderHistory,
    required this.jobOffer,
  });

  final OrderHistoryResponse orderHistory;
  final JobOfferExpiryResponse jobOffer;

  factory OrderHistoryWithJobOfferResponse.fromJson(Map<String, dynamic> json) {
    return OrderHistoryWithJobOfferResponse(
      orderHistory: OrderHistoryResponse.fromJson(json),
      jobOffer: json['job_offer'] != null
          ? JobOfferExpiryResponse.fromJson(
              json['job_offer'] as Map<String, dynamic>,
            )
          : JobOfferExpiryResponse(expiresAtUnix: 0, expiresInSeconds: 0),
    );
  }

  int get orderId => orderHistory.orderId;
  Order get order => orderHistory.toEntity();
  JobOfferExpiry get jobOfferExpiry => jobOffer.toEntity();
}
