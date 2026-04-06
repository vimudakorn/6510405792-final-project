import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/rider/domain/repositories/rider_repository.dart';

class RegisterRiderUseCase {
  final RiderRepository repository;

  RegisterRiderUseCase(this.repository);

  Future<Result<void>> call({
    required String studentCardFrontPath,
    required String studentCardBackPath,
    required String firstName,
    required String lastName,
    required String studentId,
    required String faculty,
    required String department,
  }) async {
    try {
      final result = await repository.registerRider(
        studentCardFrontPath: studentCardFrontPath,
        studentCardBackPath: studentCardBackPath,
        firstName: firstName,
        lastName: lastName,
        studentId: studentId,
        faculty: faculty,
        department: department,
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
          message: 'Failed to register rider: ${e.toString()}',
        ),
      );
    }
  }
}
