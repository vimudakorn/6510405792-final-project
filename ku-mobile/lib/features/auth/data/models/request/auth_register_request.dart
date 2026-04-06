import 'dart:io';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_register_request.freezed.dart';

@freezed
class AuthRegisterRequest with _$AuthRegisterRequest {
  const factory AuthRegisterRequest({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required DateTime dob,
    required String gender,
    required String phoneNumber,
    String? profileImagePath,
  }) = _AuthRegisterRequest;

  const AuthRegisterRequest._();

  /// Convert to FormData for multipart/form-data request
  Future<FormData> toFormData() async {
    // Format date as YYYY-MM-DD
    final dobFormatted =
        '${dob.year.toString().padLeft(4, '0')}-'
        '${dob.month.toString().padLeft(2, '0')}-'
        '${dob.day.toString().padLeft(2, '0')}';

    final formData = FormData.fromMap({
      'email': email,
      'password': password,
      'firstname': firstName,
      'lastname': lastName,
      'dob': dobFormatted,
      'gender': gender,
      'phone_number': phoneNumber,
    });

    // Add profile image if provided
    if (profileImagePath != null && profileImagePath!.isNotEmpty) {
      final file = File(profileImagePath!);
      if (await file.exists()) {
        formData.files.add(
          MapEntry(
            'file',
            await MultipartFile.fromFile(
              profileImagePath!,
              filename: file.path.split('/').last,
            ),
          ),
        );
      }
    }

    return formData;
  }
}
