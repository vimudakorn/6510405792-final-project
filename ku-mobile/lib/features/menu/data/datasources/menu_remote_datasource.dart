import 'package:dio/dio.dart';
import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/menu/data/datasources/menu_datasources.dart';
import 'package:mobile_app/features/menu/data/models/request/menu_upsert_request.dart';
import 'package:mobile_app/features/menu/data/models/response/menu_detail_response.dart';
import 'package:mobile_app/features/menu/data/models/response/total_menu_response.dart';

class MenuRemoteDatasource implements MenuDatasource {
  final DioClient _dioClient;

  MenuRemoteDatasource({required DioClient dioClient}) : _dioClient = dioClient;

  @override
  Future<ResponseList<TotalMenuResponse>> findMenusList({
    required int storeId,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.menu(storeId.toString()),
    );
    return ApiResponseFactory.createResponseList<TotalMenuResponse>(
      response.data as Map<String, dynamic>,
      (json) => TotalMenuResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseList<TotalMenuResponse>> findOwnMenusList() async {
    final response = await _dioClient.get(ApiConstants.menuOwn);
    return ApiResponseFactory.createResponseList<TotalMenuResponse>(
      response.data as Map<String, dynamic>,
      (json) => TotalMenuResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<MenuDetailResponse>> findMenuDetail({
    required int menuId,
  }) async {
    final response = await _dioClient.get(ApiConstants.menuDetail(menuId));
    return ApiResponseFactory.createResponseVo<MenuDetailResponse>(
      response.data as Map<String, dynamic>,
      (json) => MenuDetailResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<List<MenuDetailResponse>>> getMenuRecommendations({
    required double latitude,
    required double longitude,
    int k = 10,
  }) async {
    final queryParams = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'k': k,
    };
    final response = await _dioClient.get(
      ApiConstants.menuRecommendations,
      queryParameters: queryParams,
    );
    return ApiResponseFactory.createResponseVoListFromKey<MenuDetailResponse>(
      response.data as Map<String, dynamic>,
      'recommendations',
      (json) => MenuDetailResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<int>> createMenu({
    required MenuCreateRequest request,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.menuCreate,
      data: request.toJson(),
    );
    final responseData = response.data as Map<String, dynamic>;
    final header = ResponseHeader.fromJson(
      responseData['header'] as Map<String, dynamic>,
    );
    final menuId = _parseCreatedMenuId(responseData['data']);
    return ResponseVo<int>(header: header, data: menuId);
  }

  @override
  Future<ResponseVo<void>> updateMenu({
    required MenuUpdateRequest request,
  }) async {
    final response = await _dioClient.put(
      ApiConstants.menuUpdate(request.menuId),
      data: request.toJson(),
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> deleteMenu({required int menuId}) async {
    final response = await _dioClient.delete(
      ApiConstants.menuDelete(menuId),
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseVo<void>> uploadMenuImage({
    required int menuId,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    final response = await _dioClient.patch(
      ApiConstants.menuUploadImage(menuId),
      data: formData,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  // @override
  // Future<ResponseVo<void>> createOwnMenu({
  //   required String name,
  //   String? description,
  //   required String phoneNumber,
  //   required String address,
  //   required double latitude,
  //   required double longitude,
  //   required StoreType storeType,
  //   List<int>? storeCategories,
  //   List<OpenTime>? openTimes,
  // }) async {
  //   final response = await _dioClient.post(
  //     ApiConstants.storesPaging,
  //     data: {
  //       'store_name': name,
  //       'store_description': description ?? '',
  //       'phone_number': phoneNumber,
  //       'address': address,
  //       'latitude': latitude,
  //       'longitude': longitude,
  //       'store_type': storeType.value,
  //       'store_categories': storeCategories,
  //       'open_times': openTimes,
  //     },
  //   );

  //   return ApiResponseFactory.createResponseVo<void>(
  //     response.data as Map<String, dynamic>,
  //     (json) {},
  //   );
  // }
}

int? _parseCreatedMenuId(dynamic data) {
  if (data == null) return null;
  if (data is int) return data;
  if (data is num) return data.toInt();
  if (data is String) return int.tryParse(data);
  if (data is Map<String, dynamic>) {
    for (final key in ['menu_id', 'id', 'menuId']) {
      final v = data[key];
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) {
        final parsed = int.tryParse(v);
        if (parsed != null) return parsed;
      }
    }
  }
  return null;
}
