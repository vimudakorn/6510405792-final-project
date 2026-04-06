import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/admin/domain/entities/admin.dart';

part 'admin_info_response.freezed.dart';

@freezed
class AdminInfoResponse with _$AdminInfoResponse {
  const AdminInfoResponse._();

  const factory AdminInfoResponse({
    required String profileId,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    String? profileImageUrl,
  }) = _AdminInfoResponse;

  factory AdminInfoResponse.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    return AdminInfoResponse(
      profileId:
          (profile?['profile_id'] as String?) ??
          (json['profile_id'] as String?) ??
          '',
      firstName: (json['first_name'] as String?) ?? '',
      lastName: (json['last_name'] as String?) ?? '',
      email: (profile?['email'] as String?) ?? (json['email'] as String?) ?? '',
      phoneNumber:
          (profile?['phone_number'] as String?) ??
          (json['phone_number'] as String?) ??
          '',
      profileImageUrl:
          (profile?['profile_image_url'] as String?) ??
          (json['profile_image_url'] as String?),
    );
  }

  Admin toEntity() {
    return Admin(
      profileId: profileId,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      profileImageUrl: profileImageUrl,
    );
  }
}
