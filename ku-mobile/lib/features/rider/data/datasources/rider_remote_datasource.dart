import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/models/api_response_factory.dart';
import '../../../../core/models/response_vo.dart';
import '../../../../core/network/dio_client.dart';
import 'package:mobile_app/features/auth/data/models/response/token_response.dart';
import 'package:mobile_app/features/auth/data/models/response/void_response_with_optional_tokens.dart';
import '../models/response/rider_detail_response.dart';

class RiderRemoteDataSource {
  final DioClient _dioClient;

  RiderRemoteDataSource({required DioClient dioClient})
    : _dioClient = dioClient;

  Future<ResponseVo<RiderDetailResponse>> getRiderInfo() async {
    final response = await _dioClient.get(ApiConstants.riderInfo);
    return ApiResponseFactory.createResponseVo<RiderDetailResponse>(
      response.data as Map<String, dynamic>,
      (json) => RiderDetailResponse.fromJson(json),
    );
  }

  Future<ResponseVo<void>> uploadRiderImage({required String filePath}) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    final response = await _dioClient.patch(
      ApiConstants.riderUploadImage,
      data: formData,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  Future<ResponseVo<void>> deleteRiderImage() async {
    final response = await _dioClient.delete(ApiConstants.riderDeleteImage);
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  Future<VoidResponseWithOptionalTokens> registerRider({
    required String studentCardFrontPath,
    required String studentCardBackPath,
    required String firstName,
    required String lastName,
    required String studentId,
    required String faculty,
    required String department,
  }) async {
    try {
      final frontFile = File(studentCardFrontPath);
      if (!await frontFile.exists()) {
        throw ValidationException(
          message: 'Student card front image file not found',
          originalError: null,
        );
      }

      final backFile = File(studentCardBackPath);
      if (!await backFile.exists()) {
        throw ValidationException(
          message: 'Student card back image file not found',
          originalError: null,
        );
      }

      final formData = FormData.fromMap({
        'student_card_front': await MultipartFile.fromFile(
          studentCardFrontPath,
          filename: frontFile.path.split('/').last,
        ),
        'student_card_back': await MultipartFile.fromFile(
          studentCardBackPath,
          filename: backFile.path.split('/').last,
        ),
        'first_name': firstName,
        'last_name': lastName,
        'student_id': studentId,
        'faculty': faculty,
        'department': department,
      });

      final response = await _dioClient.dio.post(
        ApiConstants.riderRegister,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw ServerException(
          message: 'Invalid response from rider registration',
          statusCode: response.statusCode ?? 500,
        );
      }
      final map = body;
      final vo = ApiResponseFactory.createResponseVo<void>(map, (_) {});
      if (!vo.isSuccess) {
        throw ServerException(
          message: vo.errorMessage ?? 'Rider registration failed',
          statusCode: response.statusCode ?? 400,
        );
      }
      TokenResponse? inline;
      final rawData = map['data'];
      if (rawData is Map<String, dynamic>) {
        inline = TokenResponse.tryParseInline(rawData);
      }
      return VoidResponseWithOptionalTokens(response: vo, inlineTokens: inline);
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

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

  String? _extractErrorMessage(dynamic responseData) {
    if (responseData == null) return null;
    if (responseData is! Map<String, dynamic>) return null;

    try {
      final header = responseData['header'];
      if (header is Map<String, dynamic>) {
        return header['message'] as String?;
      }
      return responseData['message'] as String?;
    } catch (_) {
      return null;
    }
  }
}
