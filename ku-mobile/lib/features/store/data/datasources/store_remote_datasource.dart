import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/store/data/datasources/store_datasource.dart';
import 'package:mobile_app/features/store/data/models/request/store_create_request.dart';
import 'package:mobile_app/features/store/data/models/request/store_update_request.dart';
import 'package:mobile_app/features/auth/data/models/response/token_response.dart';
import 'package:mobile_app/features/auth/data/models/response/void_response_with_optional_tokens.dart';
import 'package:mobile_app/features/store/data/models/response/store_categories_response.dart';
import 'package:mobile_app/features/store/data/models/response/store_response.dart';
import 'package:dio/dio.dart';

class StoreRemoteDatasource implements StoreDatasource {
  final DioClient _dioClient;

  StoreRemoteDatasource({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<ResponsePaging<StoreResponse>> findStoresPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    String? query,
    required double latitude,
    required double longitude,
  }) async {
    // API expects filter string in `q` param (e.g. is_open=true,min_price=0,max_price=200,store_type=delivery-only,store_category_id=1|2)
    final qValue = (query != null && query.isNotEmpty) ? query : search;
    final queryParams = <String, dynamic>{
      'offset': page - 1, // Convert page (1-based) to offset (0-based)
      'size': pageSize,
      'q': qValue,
      'sortField': sortField,
      'sortType': sortType,
      'latitude': latitude,
      'longitude': longitude,
    };

    final response = await _dioClient.get(
      ApiConstants.storesPaging,
      queryParameters: queryParams,
    );
    return ApiResponseFactory.createResponsePaging<StoreResponse>(
      response.data as Map<String, dynamic>,
      (json) => StoreResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<List<StoreResponse>>> getRecommendations({
    required double latitude,
    required double longitude,
  }) async {
    final queryParams = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
    };
    final response = await _dioClient.get(
      ApiConstants.storeRecommendations,
      queryParameters: queryParams,
    );
    return ApiResponseFactory.createResponseVoListFromKey<StoreResponse>(
      response.data as Map<String, dynamic>,
      'recommendations',
      (json) => StoreResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseList<StoreCategoriesResponse>> getStoreCategories() async {
    final response = await _dioClient.get(ApiConstants.storeCategories);
    final raw = response.data as Map<String, dynamic>;
    return ApiResponseFactory.createResponseList<StoreCategoriesResponse>(
      ApiResponseFactory.withListResponseHeader(raw),
      StoreCategoriesResponse.fromJson,
    );
  }

  @override
  Future<VoidResponseWithOptionalTokens> createOwnStore({
    required StoreCreateRequest request,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.storesPaging,
      data: request.toJson(),
    );

    final map = response.data as Map<String, dynamic>;
    final vo = ApiResponseFactory.createResponseVo<void>(
      map,
      (json) {},
    );
    TokenResponse? inline;
    final rawData = map['data'];
    if (rawData is Map<String, dynamic>) {
      inline = TokenResponse.tryParseInline(rawData);
    }
    return VoidResponseWithOptionalTokens(response: vo, inlineTokens: inline);
  }

  @override
  Future<ResponseVo<void>> updateOwnStore({
    required StoreUpdateRequest request,
  }) async {
    final response = await _dioClient.put(
      ApiConstants.storeUpdate,
      data: request.toJson(),
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> uploadOwnStoreImage({required String filePath}) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    final response = await _dioClient.patch(
      ApiConstants.storeUploadImage,
      data: formData,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> deleteOwnStoreImage() async {
    final response = await _dioClient.delete(ApiConstants.storeDeleteImage);
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<StoreResponse>> getOwnStore() async {
    final response = await _dioClient.get(ApiConstants.storeOwnInfo);
    return ApiResponseFactory.createResponseVo<StoreResponse>(
      response.data,
      (json) => StoreResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<StoreResponse>> getStoreDetail(
    int storeId, {
    double? latitude,
    double? longitude,
  }) async {
    final queryParams = <String, dynamic>{};
    if (latitude != null) queryParams['latitude'] = latitude;
    if (longitude != null) queryParams['longitude'] = longitude;
    final response = await _dioClient.get(
      ApiConstants.storeDetail(storeId),
      queryParameters:
          queryParams.isEmpty ? null : queryParams,
    );
    return ApiResponseFactory.createResponseVo<StoreResponse>(
      response.data,
      (json) => StoreResponse.fromJson(json),
    );
  }
}
