import 'package:dio/dio.dart';
import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/favorite_store/data/datasources/favorite_store_datasource.dart';
import 'package:mobile_app/features/favorite_store/data/models/request/favorite_store_add_request.dart';
import 'package:mobile_app/features/favorite_store/data/models/response/favorite_store_list_item_response.dart';
import 'package:mobile_app/features/store/data/models/response/store_response.dart';

class FavoriteStoreRemoteDatasource implements FavoriteStoreDatasource {
  FavoriteStoreRemoteDatasource({required DioClient dioClient})
    : _dioClient = dioClient;

  final DioClient _dioClient;

  @override
  Future<ResponseList<FavoriteStoreListItemResponse>> getFavoriteStoreList() async {
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiConstants.favoriteStoreList,
    );
    return ApiResponseFactory.createResponseList<FavoriteStoreListItemResponse>(
      response.data as Map<String, dynamic>,
      FavoriteStoreListItemResponse.fromJson,
    );
  }

  @override
  Future<ResponsePaging<StoreResponse>> findFavoriteStoresPaging({
    required int page,
    required int pageSize,
    required double latitude,
    required double longitude,
  }) async {
    final queryParams = <String, dynamic>{
      'lat': latitude,
      'long': longitude,
      'offset': page - 1,
      'limit': pageSize,
    };
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiConstants.favoriteStorePaging,
      queryParameters: queryParams,
    );
    return ApiResponseFactory.createResponsePaging<StoreResponse>(
      response.data as Map<String, dynamic>,
      StoreResponse.fromJson,
    );
  }

  @override
  Future<int> addFavoriteStore(FavoriteStoreAddRequest request) async {
    final response = await _dioClient.post<dynamic>(
      ApiConstants.favoriteStorePaging,
      data: request.toJson(),
      options: Options(validateStatus: (s) => s != null && s < 500),
    );
    return response.statusCode ?? 0;
  }

  @override
  Future<int> removeFavoriteStore(int storeId) async {
    final response = await _dioClient.delete<dynamic>(
      ApiConstants.favoriteStoreDelete(storeId),
      options: Options(validateStatus: (s) => s != null && s < 500),
    );
    return response.statusCode ?? 0;
  }
}
