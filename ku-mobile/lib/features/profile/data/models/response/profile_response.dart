import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/profile/domain/entities/profile.dart';
import 'package:mobile_app/features/profile/domain/types/gender_type.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';

part 'profile_response.freezed.dart';

int? _behaviorScoreFromJson(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

@freezed
class ProfileResponse with _$ProfileResponse {
  const factory ProfileResponse({
    required String firstName,
    required String lastName,
    required String fullName,
    required String email,
    String? profileImageUrl,
    DateTime? dob,
    GenderType? gender,
    required String phoneNumber,
    int? behaviorScore,
  }) = _ProfileResponse;

  const ProfileResponse._();

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    DateTime? parseDob(String? dobString) {
      if (dobString == null) return null;
      try {
        return DateTimeUtils.parseUtc(dobString);
      } catch (e) {
        return null;
      }
    }

    return ProfileResponse(
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      profileImageUrl: json['profile_image_url'] as String?,
      dob: parseDob(json['dob'] as String?),
      gender: GenderType.fromString(json['gender'] as String?),
      phoneNumber: json['phone_number'] as String,
      behaviorScore: _behaviorScoreFromJson(json['behavior_score']) ??
          _behaviorScoreFromJson(json['behaviorScore']),
    );
  }

  Profile toEntity() {
    return Profile(
      firstName: firstName,
      lastName: lastName,
      fullName: fullName,
      email: email,
      profileImageUrl: profileImageUrl,
      dob: dob,
      gender: gender,
      phoneNumber: phoneNumber,
      behaviorScore: behaviorScore,
    );
  }
}
