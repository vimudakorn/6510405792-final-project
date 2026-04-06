import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/token.dart';
import '../repositories/auth_repository.dart';

/// Use case for refreshing access token
class RefreshTokenUseCase {
  final AuthRepository repository;

  RefreshTokenUseCase(this.repository);

  /// Execute the use case
  /// Returns new token if refresh is successful
  Future<Result<Token>> call() async {
    try {
      // Get stored token (which contains refresh token)
      final tokenResult = await repository.getStoredToken();

      final storedToken = tokenResult.when(
        success: (data) => data,
        error: (_) => null,
      );

      // No token found
      if (storedToken == null || storedToken.refreshToken.isEmpty) {
        return Result.failure(
          Failure.auth(message: 'No refresh token available'),
        );
      }

      // Call repository to refresh token
      return await repository.refreshToken(storedToken.refreshToken);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to refresh token: ${e.toString()}'),
      );
    }
  }
}
