import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/rider/domain/entities/rider_detail.dart';

part 'rider_detail_response.freezed.dart';

@freezed
class RiderDetailResponse with _$RiderDetailResponse {
  const RiderDetailResponse._();

  const factory RiderDetailResponse({
    required int riderId,
    required String profileId,
    required String firstName,
    required String lastName,
    required String riderFullName,
    required String studentId,
    required String faculty,
    required String department,
    required String phoneNumber,
    double? rating,
    required bool isVerify,
    String? profileImageUrl,
    int? behaviorScore,
    double? todayEarnings,
  }) = _RiderDetailResponse;

  factory RiderDetailResponse.fromJson(Map<String, dynamic> json) {
    int parseRiderId(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return RiderDetailResponse(
      riderId: parseRiderId(json['rider_id']),
      profileId: (json['profile_id'] as String?) ?? '',
      firstName: (json['first_name'] as String?) ?? '',
      lastName: (json['last_name'] as String?) ?? '',
      riderFullName: (json['rider_fullname'] as String?) ?? '',
      studentId: (json['student_id'] as String?) ?? '',
      faculty: (json['faculty'] as String?) ?? '',
      department: (json['department'] as String?) ?? '',
      phoneNumber: (json['phone_number'] as String?) ?? '',
      rating: (json['rating'] as num?)?.toDouble(),
      isVerify: (json['is_verify'] as bool?) ?? false,
      profileImageUrl: json['profile_image_url'] as String?,
      behaviorScore: (json['behavior_score'] as num?)?.toInt(),
      todayEarnings: (json['today_earnings'] as num?)?.toDouble(),
    );
  }

  RiderDetail toEntity() {
    return RiderDetail(
      riderId: riderId,
      profileId: profileId,
      firstName: firstName,
      lastName: lastName,
      riderFullName: riderFullName,
      studentId: studentId,
      faculty: faculty,
      department: department,
      phoneNumber: phoneNumber,
      rating: rating,
      isVerify: isVerify,
      profileImageUrl: profileImageUrl,
      behaviorScore: behaviorScore,
      todayEarnings: todayEarnings,
    );
  }
}
