import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

class FindAdminDirectoryPaginationUsecase {
  FindAdminDirectoryPaginationUsecase(this.repository);

  final AdminRepository repository;

  Future<Result<PagedResult<AdminDirectoryItem>>> call({
    required AdminDirectoryType type,
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    try {
      final result = await repository.findAdminDirectoryPagination(
        type: type,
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
          message: 'Failed to find admin directory: ${e.toString()}',
        ),
      );
    }
  }
}
