import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/token.dart';

/// Local data source for authentication (storage operations)
abstract class AuthLocalDataSource {
  /// Get stored token
  Future<Token?> getToken();

  /// Save token to secure storage
  Future<void> saveToken(Token token);

  /// Clear all authentication data
  Future<void> clearToken();

  /// Check if token exists
  Future<bool> hasToken();
}

/// Implementation of AuthLocalDataSource using SecureStorage
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorage _secureStorage;

  AuthLocalDataSourceImpl(this._secureStorage);

  @override
  Future<Token?> getToken() async {
    try {
      final accessToken = await _secureStorage.getToken();

      // No token stored
      if (accessToken == null || accessToken.isEmpty) {
        return null;
      }

      final refreshToken = await _secureStorage.getRefreshToken();

      return Token(accessToken: accessToken, refreshToken: refreshToken ?? '');
    } catch (e) {
      throw CacheException(
        message: 'Failed to get token from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> saveToken(Token token) async {
    try {
      await _secureStorage.setToken(token.accessToken);
      await _secureStorage.setRefreshToken(token.refreshToken);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save token to storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      await _secureStorage.clearAuthData();
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear token from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<bool> hasToken() async {
    try {
      final token = await _secureStorage.getToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
