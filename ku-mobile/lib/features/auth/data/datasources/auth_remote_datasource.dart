import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/models/api_response_factory.dart';
import '../../../../core/models/response_vo.dart';
import '../../../../core/network/dio_client.dart';
import '../models/request/auth_google_login_request.dart';
import '../models/request/auth_login_request.dart';
import '../models/request/auth_register_request.dart';
import '../models/response/token_response.dart';
import 'auth_datasource.dart';

/// Remote data source for authentication (API calls)
class AuthRemoteDataSource implements AuthDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSource({required DioClient dioClient}) : _dioClient = dioClient;

  @override
  Future<ResponseVo<TokenResponse>> login({
    required AuthLoginRequest request,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.authLogin,
        data: request.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<TokenResponse>(
        responseData,
        (json) => TokenResponse.fromJson(json),
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<TokenResponse>> googleLogin({
    required AuthGoogleLoginRequest request,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.authLoginGoogle,
        data: request.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<TokenResponse>(
        responseData,
        (json) => TokenResponse.fromJson(json),
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  /// Refresh access token using refresh token
  /// Sends refresh token in Authorization header as Bearer token
  Future<ResponseVo<TokenResponse>> refreshToken({
    required String refreshToken,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.authToken,
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<TokenResponse>(
        responseData,
        (json) => TokenResponse.fromJson(json),
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<TokenResponse>> register({
    required AuthRegisterRequest request,
  }) async {
    try {
      final formData = await request.toFormData();

      final response = await _dioClient.dio.post(
        ApiConstants.authRegister,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<TokenResponse>(
        responseData,
        (json) => TokenResponse.fromJson(json),
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  /// Logout (notify server)
  Future<void> logout() async {
    try {
      await _dioClient.post(ApiConstants.authLogout);
    } on DioException catch (e) {
      // Even if logout fails on server, we continue
      // Local token will still be cleared
      debugPrint('Logout server call failed: ${e.message}');
    }
  }

  /// Handle Dio exceptions and throw appropriate app exceptions
  Never _handleDioException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      throw NetworkException(
        message: 'Network error occurred',
        originalError: e,
      );
    }

    final statusCode = e.response?.statusCode;
    final message =
        _extractErrorMessage(e.response?.data) ??
        e.response?.statusMessage ??
        'Server error occurred';

    if (statusCode == 401) {
      throw AuthException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 403) {
      throw PermissionException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 404) {
      throw NotFoundException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 409) {
      throw ConflictException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 429) {
      throw RateLimitException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode != null && statusCode >= 500) {
      throw ServerException(
        message: message,
        statusCode: statusCode,
        code: statusCode.toString(),
        originalError: e,
      );
    } else {
      throw ServerException(
        message: message,
        statusCode: statusCode,
        originalError: e,
      );
    }
  }

  /// Extract error message from response data
  String? _extractErrorMessage(dynamic responseData) {
    if (responseData == null) return null;
    if (responseData is! Map<String, dynamic>) return null;

    try {
      // Try to get message from header
      final header = responseData['header'];
      if (header is Map<String, dynamic>) {
        return header['message'] as String?;
      }

      // Try to get message directly
      return responseData['message'] as String?;
    } catch (e) {
      return null;
    }
  }
}
