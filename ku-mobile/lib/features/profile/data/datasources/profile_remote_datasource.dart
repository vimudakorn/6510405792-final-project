import 'package:dio/dio.dart';
import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_datasource.dart';
import 'package:mobile_app/features/profile/domain/requests/update_profile_request.dart';
import 'package:mobile_app/features/profile/data/models/response/profile_response.dart';

class ProfileRemoteDatasource implements ProfileDatasource {
  final DioClient _dioClient;

  ProfileRemoteDatasource({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<ResponseVo<ProfileResponse>> getProfile() async {
    final response = await _dioClient.get(ApiConstants.profileGet);
    return ApiResponseFactory.createResponseVo<ProfileResponse>(
      response.data,
      (json) => ProfileResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<void>> updateProfileInfo(UpdateProfileRequest request) async {
    final response = await _dioClient.patch(
      ApiConstants.profilePatchInfo,
      data: request.toJson(),
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> uploadProfileImage({required String filePath}) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    final response = await _dioClient.patch(
      ApiConstants.profileUploadImage,
      data: formData,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> deleteProfileImage() async {
    final response = await _dioClient.delete(ApiConstants.profileDeleteImage);
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }
}
