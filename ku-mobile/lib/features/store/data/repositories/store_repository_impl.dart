import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/store/data/datasources/store_datasource.dart';
import 'package:mobile_app/features/store/data/datasources/store_local_datasource.dart';
import 'package:mobile_app/features/store/data/models/request/store_create_request.dart';
import 'package:mobile_app/features/store/data/models/request/store_update_request.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/entities/store_category.dart';
import 'package:mobile_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';

// Implementation of StoreRepository
class StoreRepositoryImpl implements StoreRepository {
  final StoreDatasource _remoteDataSource;
  final StoreLocalDataSource _localDataSource;
  final AuthRepository _authRepository;

  StoreRepositoryImpl({
    required StoreDatasource remoteDataSource,
    required StoreLocalDataSource localDataSource,
    required AuthRepository authRepository,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _authRepository = authRepository;

  @override
  Future<Result<Store>> getOwnStore() async {
    try {
      final response = await _remoteDataSource.getOwnStore();
      if (response.isSuccess && response.data != null) {
        final store = response.data!.toEntity();
        // Save to local storage
        try {
          await _localDataSource.saveStore(store);
        } catch (e) {
          // Ignore local storage errors, continue with success
        }
        return Result.success(store);
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to get own store',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to get own store: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<Store>> getStoreDetail(
    int storeId, {
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await _remoteDataSource.getStoreDetail(
        storeId,
        latitude: latitude,
        longitude: longitude,
      );
      if (response.isSuccess && response.data != null) {
        final store = response.data!.toEntity();
        return Result.success(store);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to get store detail',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to get store detail: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<PagedResult<Store>>> findStoresPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    String? query,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _remoteDataSource.findStoresPaging(
        page: page,
        pageSize: pageSize,
        search: search,
        sortField: sortField,
        sortType: sortType,
        query: query,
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
          message: response.errorMessage ?? 'Failed to find stores',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to find stores: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<List<Store>>> getRecommendations({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _remoteDataSource.getRecommendations(
        latitude: latitude,
        longitude: longitude,
      );
      if (response.isSuccess && response.data != null) {
        final stores = response.data!.map((e) => e.toEntity()).toList();
        return Result.success(stores);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to get recommendations',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to get recommendations: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<List<StoreCategory>>> getStoreCategories() async {
    try {
      final response = await _remoteDataSource.getStoreCategories();
      if (response.isSuccess && response.data != null) {
        final list =
            response.data!.map((e) => e.toEntity()).toList()
              ..sort((a, b) => a.storeCategoryId.compareTo(b.storeCategoryId));
        return Result.success(list);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to get store categories',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to get store categories: ${e.toString()}',
        ),
      );
    }
  }

  @override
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
  }) async {
    try {
      final request = StoreCreateRequest(
        name: name,
        description: description,
        phoneNumber: phoneNumber,
        address: address,
        latitude: latitude,
        longitude: longitude,
        storeType: storeType,
        storeCategories: storeCategories,
        openTimes: openTimes,
      );

      final apiResult = await _remoteDataSource.createOwnStore(
        request: request,
      );
      final response = apiResult.response;
      if (response.isSuccess) {
        final inline = apiResult.inlineTokens;
        if (inline != null) {
          final persist = await _authRepository.persistToken(inline.toEntity());
          if (persist.isFailure) {
            return Result.failure(persist.failure);
          }
        }
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to create own store',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to create own store: ${e.toString()}',
        ),
      );
    }
  }

  @override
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
  }) async {
    try {
      final request = StoreUpdateRequest(
        storeType: storeType,
        storeStatus: storeStatus,
        storeName: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
        phoneNumber: phoneNumber,
        storeCategoryIds: storeCategoryIds,
        openTimes: openTimes,
      );
      final response = await _remoteDataSource.updateOwnStore(request: request);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update own store',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update own store: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> uploadOwnStoreImage({required String filePath}) async {
    try {
      final response = await _remoteDataSource.uploadOwnStoreImage(
        filePath: filePath,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to upload store image',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to upload store image: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteOwnStoreImage() async {
    try {
      final response = await _remoteDataSource.deleteOwnStoreImage();
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete store image',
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
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to delete store image: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<Store?>> getStoredStore() async {
    try {
      final store = await _localDataSource.getStore();
      return Result.success(store);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to get stored store: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveStoreLocally(Store store) async {
    try {
      await _localDataSource.saveStore(store);
      return Result.success(null);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to save store locally: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearStoreLocally() async {
    try {
      await _localDataSource.clearStore();
      return Result.success(null);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to clear store locally: ${e.toString()}',
        ),
      );
    }
  }
}
