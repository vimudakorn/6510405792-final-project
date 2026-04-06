import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/profile/domain/types/gender_type.dart';

part 'profile.freezed.dart';

@freezed
class Profile with _$Profile {
  const factory Profile({
    required String firstName,
    required String lastName,
    required String fullName,
    required String email,
    String? profileImageUrl,
    DateTime? dob,
    GenderType? gender,
    required String phoneNumber,
    int? behaviorScore,
  }) = _Profile;

  const Profile._();
}
