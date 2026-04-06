import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/review/data/datasources/review_datasource.dart';
import 'package:mobile_app/features/review/data/models/response/store_review_item_response.dart';
import 'package:mobile_app/features/review/domain/entities/store_review_item.dart';
import 'package:mobile_app/features/review/domain/repositories/review_repository.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewDatasource _remoteDataSource;

  ReviewRepositoryImpl({required ReviewDatasource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<void>> submitRiderReview({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    try {
      final response = await _remoteDataSource.submitRiderReview(
        orderId: orderId,
        stars: stars,
        comment: comment,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to submit rider review',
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
          message: 'Failed to submit rider review: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> submitStoreReview({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    try {
      final response = await _remoteDataSource.submitStoreReview(
        orderId: orderId,
        stars: stars,
        comment: comment,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to submit store review',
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
          message: 'Failed to submit store review: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<PagedResult<StoreReviewItem>>> findStoreReviewsPagination({
    required int storeId,
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
  }) async {
    try {
      final response = await _remoteDataSource.findStoreReviewsPagination(
        storeId: storeId,
        page: page,
        pageSize: pageSize,
        search: search,
        sortField: sortField,
        sortType: sortType,
      );
      if (response.isSuccess) {
        final items =
            (response.data ?? const <StoreReviewItemResponse>[])
                .whereType<StoreReviewItemResponse>()
                .map((e) => e.toEntity())
                .toList();
        final paging = response.pagination;
        return Result.success(
          PagedResult<StoreReviewItem>(
            items: items,
            pageSize: paging?.pageSize ?? pageSize,
            page: paging?.page ?? page,
            hasNextPage: paging?.hasNextPage ?? false,
          ),
        );
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to fetch store reviews',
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
          message: 'Failed to fetch store reviews: ${e.toString()}',
        ),
      );
    }
  }
}
