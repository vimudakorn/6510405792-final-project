import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/entities/store_category.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';

abstract class StoreRepository {
  Future<Result<Store>> getOwnStore();

  Future<Result<Store>> getStoreDetail(
    int storeId, {
    double? latitude,
    double? longitude,
  });

  Future<Result<PagedResult<Store>>> findStoresPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    String? query,
    required double latitude,
    required double longitude,
  });

  Future<Result<List<Store>>> getRecommendations({
    required double latitude,
    required double longitude,
  });

  Future<Result<List<StoreCategory>>> getStoreCategories();

  Future<Result<void>> createOwnStore({
    required String name,
    String? description,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
    required StoreType storeType,
    List<int>? storeCategories,
    List<OpenTime>? openTimes,
  });

  Future<Result<void>> updateOwnStore({
    required String name,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
    required StoreType storeType,
    required StoreStatus storeStatus,
    List<int>? storeCategoryIds,
    List<OpenTime>? openTimes,
  });

  Future<Result<void>> uploadOwnStoreImage({
    required String filePath,
  });

  Future<Result<void>> deleteOwnStoreImage();

  /// Get stored store from local storage
  Future<Result<Store?>> getStoredStore();

  /// Save store to local storage
  Future<Result<void>> saveStoreLocally(Store store);

  /// Clear store from local storage
  Future<Result<void>> clearStoreLocally();
}
