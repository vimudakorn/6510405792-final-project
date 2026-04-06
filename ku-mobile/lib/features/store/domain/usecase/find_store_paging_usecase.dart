// Use case for finding stores paging
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';

class FindStorePagingUseCase {
  final StoreRepository repository;

  FindStorePagingUseCase(this.repository);

  Future<Result<PagedResult<Store>>> call({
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
      final result = await repository.findStoresPaging(
        page: page,
        pageSize: pageSize,
        search: search,
        sortField: sortField,
        sortType: sortType,
        query: query,
        latitude: latitude,
        longitude: longitude,
      );
      return result.when(
        success: (pagingResult) => Result.success(pagingResult),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to find stores paging: ${e.toString()}',
        ),
      );
    }
  }
}
