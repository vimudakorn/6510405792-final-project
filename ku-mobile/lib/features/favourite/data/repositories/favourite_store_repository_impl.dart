import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/favourite/data/datasources/favourite_store_datasource.dart';
import 'package:mobile_app/features/favourite/data/models/response/favourite_store_response.dart';
import 'package:mobile_app/features/favourite/domain/entities/favourite_store.dart';
import 'package:mobile_app/features/favourite/domain/repositories/favourite_store_repository.dart';

// // Implementation of StoreRepository
// class FavouriteStoreRepositoryImpl implements FavouriteStoreRepository {
//   final FavouriteStoreDatasource _remoteDataSource;
//   // final FavouriteStoreLocalDataSource _localDataSource;

//   FavouriteStoreRepositoryImpl({
//     required FavouriteStoreDatasource remoteDataSource,
//     // required FavouriteStoreLocalDataSource localDataSource,
//   }) : _remoteDataSource = remoteDataSource;
  
//   @override
//   Future<Result<void>> createOwnFavouriteStore({required int storeId}) {
//     // TODO: implement createOwnFavouriteStore
//     throw UnimplementedError();
//   }
  
//   @override
//   Future<Result<void>> deleteOwnFavouriteStore({required int storeId}) {
//     // TODO: implement deleteOwnFavouriteStore
//     throw UnimplementedError();
//   }
  
//   @override
//   Future<Result<FavouriteStore>> getOwnFavouriteStore() {
//     // TODO: implement getOwnFavouriteStore
//     throw UnimplementedError();
//   }
//       //,  _localDataSource = localDataSource;
// }

class FavouriteStoreRepositoryImpl implements FavouriteStoreRepository {
  final FavouriteStoreDatasource _remoteDataSource;

  FavouriteStoreRepositoryImpl({
    required FavouriteStoreDatasource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<void>> createOwnFavouriteStore({
    required int storeId,
  }) async {
    try {
      final response = await _remoteDataSource.userCreateOwnFavouriteStore(
        storeId: storeId,
      );

      if (response.isSuccess) {
        return Result.success(null);
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ??
              'Failed to create favourite store',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message:
              'Failed to create favourite store: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteOwnFavouriteStore({
    required int storeId,
  }) async {
    try {
      final response = await _remoteDataSource.userDeleteOwnFavouriteStore(
        storeId: storeId,
      );

      if (response.isSuccess) {
        return Result.success(null);
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ??
              'Failed to delete favourite store',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message:
              'Failed to delete favourite store: ${e.toString()}',
        ),
      );
    }
  }
  
  @override
  Future<Result<List<FavouriteStore>>> getOwnFavouriteStore() {
    // TODO: implement getOwnFavouriteStore
    throw UnimplementedError();
  }
 

  // @override
  // Future<Result<List<FavouriteStore>>> findOwnFavouriteStore() async {
  //   try {
  //     final response =
  //         await _remoteDataSource.userCreateOwnFavouriteStore();

  //     if (response.isSuccess) {
  //       final items =
  //           (response.data ?? const <FavouriteStoreResponse>[])
  //               .whereType<FavouriteStoreResponse>()
  //               .map((e) => e.toEntity())
  //               .toList();

  //       return Result.success(items);
  //     }

  //     return Result.failure(
  //       Failure.server(
  //         message: response.errorMessage ??
  //             'Failed to fetch favourite stores',
  //       ),
  //     );
  //   } on NetworkException catch (e) {
  //     return Result.failure(Failure.network(message: e.message));
  //   } on AuthException catch (e) {
  //     return Result.failure(Failure.auth(message: e.message));
  //   } on ServerException catch (e) {
  //     return Result.failure(
  //       Failure.server(
  //         message: e.message,
  //         statusCode: e.statusCode,
  //       ),
  //     );
  //   } on CacheException catch (e) {
  //     return Result.failure(Failure.cache(message: e.message));
  //   } catch (e) {
  //     return Result.failure(
  //       Failure.unexpected(
  //         message:
  //             'Failed to fetch favourite stores: ${e.toString()}',
  //       ),
  //     );
  //   }
  // }
  
}