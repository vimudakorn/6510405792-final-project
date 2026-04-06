import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/features/favorite_store/data/datasources/favorite_store_datasource.dart';
import 'package:mobile_app/features/favorite_store/data/models/request/favorite_store_add_request.dart';
import 'package:mobile_app/features/favorite_store/data/models/response/favorite_store_list_item_response.dart';
import 'package:mobile_app/features/store/data/models/response/store_response.dart';

class FavoriteStoreMockDatasource implements FavoriteStoreDatasource {
  final List<int> _ids = [];

  static ResponseHeader _okHeader() {
    return ResponseHeader(
      statusCode: 200,
      message: 'success',
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<ResponseList<FavoriteStoreListItemResponse>> getFavoriteStoreList() async {
    return ResponseList<FavoriteStoreListItemResponse>(
      header: _okHeader(),
      data: _ids
          .map(
            (id) => FavoriteStoreListItemResponse(
              storeId: id,
              storeName: 'Mock store $id',
            ),
          )
          .toList(),
    );
  }

  @override
  Future<ResponsePaging<StoreResponse>> findFavoriteStoresPaging({
    required int page,
    required int pageSize,
    required double latitude,
    required double longitude,
  }) async {
    return ResponsePaging<StoreResponse>(
      header: _okHeader(),
      data: const [],
      pagination: null,
    );
  }

  @override
  Future<int> addFavoriteStore(FavoriteStoreAddRequest request) async {
    if (_ids.contains(request.storeId)) return 409;
    _ids.add(request.storeId);
    return 201;
  }

  @override
  Future<int> removeFavoriteStore(int storeId) async {
    _ids.remove(storeId);
    return 204;
  }
}
