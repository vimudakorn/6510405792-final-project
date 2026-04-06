import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/store/data/models/request/store_create_request.dart';
import 'package:mobile_app/features/store/data/models/request/store_update_request.dart';
import 'package:mobile_app/features/auth/data/models/response/void_response_with_optional_tokens.dart';
import 'package:mobile_app/features/store/data/models/response/store_categories_response.dart';
import 'package:mobile_app/features/store/data/models/response/store_response.dart';

abstract class StoreDatasource {
  // Future<ResponseVo<void>> userUpdateOwnStore({
  //   required String name,
  //   required String description,
  //   required String address,
  //   required String phoneNumber,
  //   required String email,
  //   required String password,
  // });

  Future<ResponsePaging<StoreResponse>> findStoresPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    String? query,
    required double latitude,
    required double longitude,
  });

  Future<ResponseVo<List<StoreResponse>>> getRecommendations({
    required double latitude,
    required double longitude,
  });

  Future<ResponseList<StoreCategoriesResponse>> getStoreCategories();

  Future<VoidResponseWithOptionalTokens> createOwnStore({
    required StoreCreateRequest request,
  });

  Future<ResponseVo<void>> updateOwnStore({
    required StoreUpdateRequest request,
  });

  Future<ResponseVo<void>> uploadOwnStoreImage({
    required String filePath,
  });

  Future<ResponseVo<void>> deleteOwnStoreImage();

  Future<ResponseVo<StoreResponse>> getOwnStore();

  Future<ResponseVo<StoreResponse>> getStoreDetail(
    int storeId, {
    double? latitude,
    double? longitude,
  });
}
