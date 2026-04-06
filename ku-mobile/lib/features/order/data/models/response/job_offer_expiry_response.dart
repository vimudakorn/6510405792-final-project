import 'package:mobile_app/features/order/domain/entities/job_offer_expiry.dart';

/// Response model for job_offer.job_offer (expires_at_unix, expires_in_seconds).
class JobOfferExpiryResponse {
  JobOfferExpiryResponse({
    required this.expiresAtUnix,
    required this.expiresInSeconds,
  });

  final int expiresAtUnix;
  final int expiresInSeconds;

  factory JobOfferExpiryResponse.fromJson(Map<String, dynamic> json) {
    return JobOfferExpiryResponse(
      expiresAtUnix: (json['expires_at_unix'] as num?)?.toInt() ?? 0,
      expiresInSeconds: (json['expires_in_seconds'] as num?)?.toInt() ?? 0,
    );
  }

  JobOfferExpiry toEntity() {
    return JobOfferExpiry(
      expiresAtUnix: expiresAtUnix,
      expiresInSeconds: expiresInSeconds,
    );
  }
}
