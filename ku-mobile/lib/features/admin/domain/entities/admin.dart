import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin.freezed.dart';

@freezed
class Admin with _$Admin {
  const factory Admin({
    required String profileId,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    String? profileImageUrl,
  }) = _Admin;

  const Admin._();
}
