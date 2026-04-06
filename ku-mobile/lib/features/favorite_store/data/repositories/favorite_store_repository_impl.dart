import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/favorite_store/data/datasources/favorite_store_datasource.dart';
import 'package:mobile_app/features/favorite_store/data/datasources/favorite_store_local_datasource.dart';
import 'package:mobile_app/features/favorite_store/data/models/request/favorite_store_add_request.dart';
import 'package:mobile_app/features/favorite_store/domain/repositories/favorite_store_repository.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';

class FavoriteStoreRepositoryImpl implements FavoriteStoreRepository {
  FavoriteStoreRepositoryImpl({
    required FavoriteStoreDatasource remoteDataSource,
    required FavoriteStoreLocalDataSource localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource;

  final FavoriteStoreDatasource _remote;
  final FavoriteStoreLocalDataSource _local;

  @override
  Future<List<int>> getCachedFavoriteStoreIds() async {
    try {
      return await _local.getFavoriteStoreIds();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveCachedFavoriteStoreIds(List<int> ids) async {
    try {
      await _local.saveFavoriteStoreIds(ids);
    } catch (_) {}
  }

  @override
  Future<Result<List<int>>> fetchAndCacheFavoriteStoreIdList() async {
    try {
      final response = await _remote.getFavoriteStoreList();
      if (response.isSuccess && response.data != null) {
        final ids = response.data!.map((e) => e.storeId).toList();
        await saveCachedFavoriteStoreIds(ids);
        return Result.success(ids);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load favorite stores',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: e.toString()),
      );
    }
  }

  @override
  Future<Result<PagedResult<Store>>> findFavoriteStoresPaging({
    required int page,
    required int pageSize,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _remote.findFavoriteStoresPaging(
        page: page,
        pageSize: pageSize,
        latitude: latitude,
        longitude: longitude,
      );
      if (response.isSuccess && response.data != null) {
        final stores = response.data!.map((e) => e.toEntity()).toList();
        final pageSizeFromResponse = response.pageSize > 0
            ? response.pageSize
            : pageSize;
        return Result.success(
          PagedResult(
            items: stores,
            pageSize: pageSizeFromResponse,
            page: response.currentPage,
            hasNextPage: response.hasMorePages,
          ),
        );
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load favorite stores',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: e.toString()),
      );
    }
  }

  @override
  Future<Result<FavoriteStoreAddOutcome>> addFavoriteStore(int storeId) async {
    try {
      final status = await _remote.addFavoriteStore(
        FavoriteStoreAddRequest(storeId: storeId),
      );
      if (status == 201) {
        return Result.success(FavoriteStoreAddOutcome.created);
      }
      if (status == 409) {
        return Result.success(FavoriteStoreAddOutcome.alreadyExists);
      }
      return Result.failure(
        Failure.server(
          message: 'Failed to add favorite store',
          statusCode: status,
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: e.toString()),
      );
    }
  }

  @override
  Future<Result<void>> removeFavoriteStore(int storeId) async {
    try {
      final status = await _remote.removeFavoriteStore(storeId);
      if (status == 204) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: 'Failed to remove favorite store',
          statusCode: status,
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: e.toString()),
      );
    }
  }
}
