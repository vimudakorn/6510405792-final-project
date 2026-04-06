import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';

/// Result of POST /favorite/store
enum FavoriteStoreAddOutcome {
  created,
  alreadyExists,
}

abstract class FavoriteStoreRepository {
  Future<List<int>> getCachedFavoriteStoreIds();

  Future<void> saveCachedFavoriteStoreIds(List<int> ids);

  /// GET /favorite/store/list — replaces cache on success.
  Future<Result<List<int>>> fetchAndCacheFavoriteStoreIdList();

  Future<Result<PagedResult<Store>>> findFavoriteStoresPaging({
    required int page,
    required int pageSize,
    required double latitude,
    required double longitude,
  });

  Future<Result<FavoriteStoreAddOutcome>> addFavoriteStore(int storeId);

  Future<Result<void>> removeFavoriteStore(int storeId);
}
