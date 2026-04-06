import 'package:mobile_app/features/profile/domain/types/gender_type.dart';

/// PATCH /profile/info body (fields optional / omitempty on backend).
class UpdateProfileRequest {
  const UpdateProfileRequest({
    this.firstName,
    this.lastName,
    this.dob,
    this.gender,
    this.phoneNumber,
  });

  final String? firstName;
  final String? lastName;
  final DateTime? dob;
  final GenderType? gender;
  final String? phoneNumber;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    final fn = firstName?.trim();
    final ln = lastName?.trim();
    final phone = phoneNumber?.trim();
    if (fn != null && fn.isNotEmpty) map['first_name'] = fn;
    if (ln != null && ln.isNotEmpty) map['last_name'] = ln;
    if (dob != null) {
      map['dob'] = dob!.toUtc().toIso8601String();
    }
    if (gender != null) map['gender'] = gender!.value;
    if (phone != null && phone.isNotEmpty) map['phone_number'] = phone;
    return map;
  }
}
