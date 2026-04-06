import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/review/domain/repositories/review_repository.dart';

class SubmitStoreReviewUseCase {
  final ReviewRepository repository;

  SubmitStoreReviewUseCase(this.repository);

  Future<Result<void>> call({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    try {
      final result = await repository.submitStoreReview(
        orderId: orderId,
        stars: stars,
        comment: comment,
      );
      return result.when(
        success: (data) => Result.success(data),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to submit store review: ${e.toString()}',
        ),
      );
    }
  }
}
