import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/favourite/data/models/response/favourite_store_response.dart';

abstract class FavouriteStoreDatasource {
  Future<ResponseVo<void>> userCreateOwnFavouriteStore({
    required int storeId
  });

  Future<ResponseVo<void>> userDeleteOwnFavouriteStore({
    required int storeId
  });

  Future<ResponsePaging<FavouriteStoreResponse>> findFavouriteStoresPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    String? query,
  });
}
