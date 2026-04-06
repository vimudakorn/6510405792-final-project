import '../../../../core/error/result.dart';
import '../repositories/auth_repository.dart';

/// Use case for logging out user
class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  /// Execute the use case
  /// Clears all authentication data
  Future<Result<void>> call() async {
    return await repository.logout();
  }
}

