import '../../../../core/error/result.dart';
import '../entities/token.dart';

/// Authentication repository interface
abstract class AuthRepository {
  /// Login with email and password
  Future<Result<Token>> loginEmail({
    required String email,
    required String password,
  });

  /// Login with Google ID token
  Future<Result<Token>> loginGoogle({required String idToken});

  /// Refresh access token using refresh token
  Future<Result<Token>> refreshToken(String refreshToken);

  /// Get stored token from local storage
  Future<Result<Token?>> getStoredToken();

  /// Clear stored token
  Future<Result<void>> clearToken();

  /// Persist tokens from an API response (e.g. inline JWT after store/rider registration).
  Future<Result<void>> persistToken(Token token);

  /// Logout (clear local data and optionally notify server)
  Future<Result<void>> logout();

  /// Register with email and password
  Future<Result<void>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required DateTime dob,
    required String gender,
    required String phoneNumber,
    String? profileImagePath,
  });
}
