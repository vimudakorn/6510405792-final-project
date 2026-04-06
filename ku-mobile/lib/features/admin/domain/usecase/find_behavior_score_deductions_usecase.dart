import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/admin/domain/entities/behavior_score_deduction_item.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';

class FindBehaviorScoreDeductionsUsecase {
  FindBehaviorScoreDeductionsUsecase(this.repository);

  final AdminRepository repository;

  Future<Result<PagedResult<BehaviorScoreDeductionItem>>> call({
    required String q,
    required int offset,
    required int size,
  }) async {
    try {
      final result = await repository.findBehaviorScoreDeductions(
        q: q,
        offset: offset,
        size: size,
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
          message: 'Failed to find behavior deductions: ${e.toString()}',
        ),
      );
    }
  }
}
