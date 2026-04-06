import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/features/favorite_store/data/models/request/favorite_store_add_request.dart';
import 'package:mobile_app/features/favorite_store/data/models/response/favorite_store_list_item_response.dart';
import 'package:mobile_app/features/store/data/models/response/store_response.dart';

abstract class FavoriteStoreDatasource {
  Future<ResponseList<FavoriteStoreListItemResponse>> getFavoriteStoreList();

  Future<ResponsePaging<StoreResponse>> findFavoriteStoresPaging({
    required int page,
    required int pageSize,
    required double latitude,
    required double longitude,
  });

  /// HTTP status: 201 created, 409 conflict, or error.
  Future<int> addFavoriteStore(FavoriteStoreAddRequest request);

  /// HTTP status: 204 removed, or error.
  Future<int> removeFavoriteStore(int storeId);
}
