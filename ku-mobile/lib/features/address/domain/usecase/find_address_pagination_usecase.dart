import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';

class FindAddressPaginationUseCase {
  final AddressRepository repository;

  FindAddressPaginationUseCase(this.repository);

  Future<Result<PagedResult<Address>>> call({
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    try {
      final result = await repository.findAddressPagination(
        offset: offset,
        size: size,
        search: search,
        sortBy: sortBy,
        sortType: sortType,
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
          message: 'Failed to find addresses: ${e.toString()}',
        ),
      );
    }
  }
}
