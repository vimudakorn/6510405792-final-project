import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/admin/data/datasources/admin_datasource.dart';
import 'package:mobile_app/features/admin/data/models/response/admin_directory_item_response.dart';
import 'package:mobile_app/features/admin/data/models/response/admin_info_response.dart';
import 'package:mobile_app/features/admin/data/models/response/behavior_score_deduction_response.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';
import 'package:dio/dio.dart';

class AdminRemoteDatasource implements AdminDatasource {
  final DioClient _dioClient;

  AdminRemoteDatasource({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<ResponseVo<AdminInfoResponse>> getAdminInfo() async {
    final response = await _dioClient.get(ApiConstants.adminInfo);
    return ApiResponseFactory.createResponseVo<AdminInfoResponse>(
      response.data,
      (json) => AdminInfoResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<void>> updateAdminInfo({
    required String firstName,
    required String lastName,
  }) async {
    final response = await _dioClient.patch(
      ApiConstants.adminPatchInfo,
      data: <String, dynamic>{
        'first_name': firstName,
        'last_name': lastName,
      },
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> uploadAdminImage({required MultipartFile file}) async {
    final formData = FormData.fromMap({'file': file});
    final response = await _dioClient.patch(
      ApiConstants.adminUploadImage,
      data: formData,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> deleteAdminImage() async {
    final response = await _dioClient.delete(ApiConstants.adminDeleteImage);
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponsePaging<AdminDirectoryItemResponse>>
  findAdminDirectoryPagination({
    required AdminDirectoryType type,
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    // Backend `offset` is 0-based **page index**; row skip = offset * size
    // (see offset_pagination.PageOptionsDto in API).
    final queryParams = <String, dynamic>{
      'pagination_type': 'offset',
      'offset': offset,
      'size': size,
    };
    if (search != null && search.isNotEmpty) {
      queryParams['q'] = search;
    }
    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['sort_by'] = sortBy;
    }
    if (sortType != null && sortType.isNotEmpty) {
      queryParams['sort_type'] = sortType;
    }

    final response = await _dioClient.get(
      _endpointForType(type),
      queryParameters: queryParams,
    );
    return ApiResponseFactory.createResponsePaging<AdminDirectoryItemResponse>(
      response.data as Map<String, dynamic>,
      (json) => AdminDirectoryItemResponse.fromJson(json, type: type),
    );
  }

  String _endpointForType(AdminDirectoryType type) {
    switch (type) {
      case AdminDirectoryType.user:
        return ApiConstants.adminUsers;
      case AdminDirectoryType.rider:
        return ApiConstants.adminRiders;
      case AdminDirectoryType.store:
        return ApiConstants.adminStores;
      case AdminDirectoryType.admin:
        return ApiConstants.adminAdmins;
    }
  }

  @override
  Future<ResponseVo<void>> verifyStore({required int storeId}) async {
    final response = await _dioClient.patch(
      ApiConstants.storeVerify(storeId),
      queryParameters: {'is_verify': true},
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> verifyRider({required int riderId}) async {
    final response = await _dioClient.patch(
      ApiConstants.riderVerify(riderId),
      queryParameters: {'is_verify': true},
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponsePaging<BehaviorScoreDeductionResponse>>
  findBehaviorScoreDeductions({
    required String q,
    required int offset,
    required int size,
  }) async {
    // `offset` = 0-based page index; row skip on server = offset * size
    final response = await _dioClient.get(
      ApiConstants.adminBehaviorScoreDeductions,
      queryParameters: <String, dynamic>{
        'pagination_type': 'offset',
        'offset': offset,
        'size': size,
        'q': q,
      },
    );
    return ApiResponseFactory.createResponsePaging<BehaviorScoreDeductionResponse>(
      response.data as Map<String, dynamic>,
      BehaviorScoreDeductionResponse.fromJson,
    );
  }
}
