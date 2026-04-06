import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/domain/entities/rider_info.dart';

part 'rider_info_response.freezed.dart';

@freezed
class RiderInfoResponse with _$RiderInfoResponse {
  const factory RiderInfoResponse({
    required int riderId,
    required String riderProfileId,
    required String riderFullName,
    required String riderPhoneNumber,
    String? riderImageUrl,
    double? rating,
  }) = _RiderInfoResponse;

  const RiderInfoResponse._();

  factory RiderInfoResponse.fromJson(Map<String, dynamic> json) {
    return RiderInfoResponse(
      riderId: json['rider_id'] as int,
      riderProfileId: json['rider_profile_id'] as String,
      riderFullName: json['rider_fullname'] as String,
      riderPhoneNumber: json['rider_phone_number'] as String,
      riderImageUrl: json['rider_image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
    );
  }

  RiderInfo toEntity() {
    return RiderInfo(
      riderId: riderId,
      riderProfileId: riderProfileId,
      riderFullName: riderFullName,
      riderPhoneNumber: riderPhoneNumber,
      riderImageUrl: riderImageUrl,
      rating: rating,
    );
  }
}
