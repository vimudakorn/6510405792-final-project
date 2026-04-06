import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/favourite/domain/entities/favourite_store.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';

abstract class FavouriteStoreRepository {
  Future<Result<List<FavouriteStore>>> getOwnFavouriteStore();

  // Future<Result<FavouriteStore>> getFavouriteStoreDetail(
  //   int storeId, {
  //   double? latitude,
  //   double? longitude,
  // });

  // Future<Result<PagedResult<FavouriteStore>>> findFavouriteStoresPaging({
  //   required int page,
  //   required int pageSize,
  //   required String search,
  //   required String sortField,
  //   required String sortType,
  //   String? query,
  //   required double latitude,
  //   required double longitude,
  // });

  // Future<Result<List<FavouriteStore>>> getRecommendations({
  //   required double latitude,
  //   required double longitude,
  // });

  Future<Result<void>> createOwnFavouriteStore({
    required int storeId
  });

  Future<Result<void>> deleteOwnFavouriteStore({
    required int storeId,
  });

  // Future<Result<void>> uploadOwnFavouriteStoreImage({
  //   required String filePath,
  // });

  // /// Get stored store from local storage
  // Future<Result<FavouriteStore?>> getFavouriteStoredFavouriteStore();

  // /// Save store to local storage
  // Future<Result<void>> saveFavouriteStoreLocally(FavouriteStore store);

  // /// Clear store from local storage
  // Future<Result<void>> clearFavouriteStoreLocally();
}
