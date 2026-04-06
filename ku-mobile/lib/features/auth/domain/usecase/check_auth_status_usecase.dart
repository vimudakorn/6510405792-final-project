import '../../../../core/error/result.dart';
import '../repositories/auth_repository.dart';

/// Use case for checking authentication status
/// Checks by sending refresh token to server to verify if it's still valid
class CheckAuthStatusUseCase {
  final AuthRepository repository;

  CheckAuthStatusUseCase({required this.repository});

  /// Execute the use case
  /// Sends refresh token to server to verify authentication status
  /// Returns true if refresh token is valid and can be used to get new access token
  Future<Result<bool>> call() async {
    try {
      // Get stored token from repository
      final tokenResult = await repository.getStoredToken();

      // Check if we got a token
      final token = tokenResult.when(
        success: (data) => data,
        error: (_) => null,
      );

      // No token found or no refresh token
      if (token == null || token.refreshToken.isEmpty) {
        return Result.success(false);
      }

      // Send refresh token to server to verify if it's still valid
      final refreshResult = await repository.refreshToken(token.refreshToken);

      return await refreshResult.when(
        success: (_) async {
          // Refresh token is valid, user is authenticated
          return Result.success(true);
        },
        error: (_) async {
          // Refresh token is invalid or expired, clear stored token
          await repository.clearToken();
          return Result.success(false);
        },
      );
    } catch (e) {
      // On any error, consider user as not authenticated
      // Clear token to be safe
      try {
        await repository.clearToken();
      } catch (_) {
        // Ignore clear token errors
      }
      return Result.success(false);
    }
  }
}
