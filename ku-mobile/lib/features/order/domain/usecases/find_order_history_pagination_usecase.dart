// Use case for finding order history with pagination
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';

class FindOrderHistoryPaginationUseCase {
  final OrderRepository repository;

  FindOrderHistoryPaginationUseCase(this.repository);

  Future<Result<PagedResult<Order>>> call({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    bool includeDetail = false,
    String? type,
  }) async {
    try {
      final result = await repository.findOrderHistoryPagination(
        page: page,
        pageSize: pageSize,
        search: search,
        sortField: sortField,
        sortType: sortType,
        includeDetail: includeDetail,
        type: type,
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
          message: 'Failed to find order history: ${e.toString()}',
        ),
      );
    }
  }
}
