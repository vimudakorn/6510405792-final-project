import 'dart:async';
import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_datasource.dart';
import 'package:mobile_app/features/profile/domain/requests/update_profile_request.dart';
import 'package:mobile_app/features/profile/data/models/response/profile_response.dart';

/// Mock implementation of ProfileDatasource for testing and development
class ProfileMockDatasource implements ProfileDatasource {
  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 500);

  // Mock profile data
  static const String _mockFirstName = 'John';
  static const String _mockLastName = 'Doe';
  static const String _mockFullName = 'John Doe';
  static const String _mockEmail = 'john.doe@example.com';
  static const String _mockProfileImageUrl =
      'https://via.placeholder.com/150/0000FF/808080?Text=Profile';
  static const String _mockPhoneNumber = '0812345678';

  @override
  Future<ResponseVo<ProfileResponse>> getProfile() async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock success response
    return ResponseVo<ProfileResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Profile retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: ProfileResponse(
        firstName: _mockFirstName,
        lastName: _mockLastName,
        fullName: _mockFullName,
        email: _mockEmail,
        profileImageUrl: _mockProfileImageUrl,
        phoneNumber: _mockPhoneNumber,
        behaviorScore: 100,
      ),
    );
  }

  @override
  Future<ResponseVo<void>> updateProfileInfo(UpdateProfileRequest request) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Profile updated',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> uploadProfileImage({required String filePath}) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Profile image uploaded',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> deleteProfileImage() async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Profile image deleted',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }
}
