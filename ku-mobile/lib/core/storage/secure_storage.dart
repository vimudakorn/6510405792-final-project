import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure storage for sensitive data using platform-specific encryption
///
/// Uses Keychain on iOS and EncryptedSharedPreferences on Android
/// For non-sensitive data, use AppStorage instead
class SecureStorage {
  static final SecureStorage _instance = SecureStorage._internal();
  factory SecureStorage() => _instance;

  final FlutterSecureStorage _storage;

  // Keys
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _apiKeyKey = 'api_key';
  static const String _encryptionKeyKey = 'encryption_key';
  static const String _biometricEnabledKey = 'biometric_enabled';

  // Android specific encryption options
  final _androidOptions = const AndroidOptions(
    encryptedSharedPreferences: true,
    // Use unique shared preferences name to prevent sharing data
    // with other apps that might use the same package name
    sharedPreferencesName: 'ku_delivery_secure_storage',
    // Optional: higher security on newer Android versions
    resetOnError: true,
    keyCipherAlgorithm:
        KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
    storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
  );

  // iOS specific options
  final _iosOptions = const IOSOptions(
    // Use unique access group to prevent sharing data with other apps
    // that might use the same bundle identifier
    // Note: If not set, each app uses its own Keychain automatically
    accessibility: KeychainAccessibility.first_unlock,
    synchronizable: false,
  );

  SecureStorage._internal() : _storage = const FlutterSecureStorage();

  /// Save authentication token
  Future<void> setToken(String token) async {
    await _storage.write(
      key: _tokenKey,
      value: token,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Get authentication token
  Future<String?> getToken() async {
    try {
      return await _storage.read(
        key: _tokenKey,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
    } catch (e) {
      // Return null if any error occurs
      return null;
    }
  }

  /// Save refresh token
  Future<void> setRefreshToken(String token) async {
    await _storage.write(
      key: _refreshTokenKey,
      value: token,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(
        key: _refreshTokenKey,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
    } catch (e) {
      // Return null if any error occurs
      return null;
    }
  }

  /// Save user ID
  Future<void> setUserId(String userId) async {
    await _storage.write(
      key: _userIdKey,
      value: userId,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Get user ID
  Future<String?> getUserId() async {
    return await _storage.read(
      key: _userIdKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Save API key
  Future<void> setApiKey(String apiKey) async {
    await _storage.write(
      key: _apiKeyKey,
      value: apiKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Get API key
  Future<String?> getApiKey() async {
    return await _storage.read(
      key: _apiKeyKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Save encryption key
  Future<void> setEncryptionKey(String key) async {
    await _storage.write(
      key: _encryptionKeyKey,
      value: key,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Get encryption key
  Future<String?> getEncryptionKey() async {
    return await _storage.read(
      key: _encryptionKeyKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Set whether biometric authentication is enabled
  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: _biometricEnabledKey,
      value: enabled.toString(),
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Check if biometric authentication is enabled
  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(
      key: _biometricEnabledKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
    return value == 'true';
  }

  /// Check if user is logged in
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear all authentication data
  Future<void> clearAuthData() async {
    await _storage.delete(
      key: _tokenKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
    await _storage.delete(
      key: _refreshTokenKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
    await _storage.delete(
      key: _userIdKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Save any sensitive data securely
  Future<void> write({required String key, required String value}) async {
    await _storage.write(
      key: key,
      value: value,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Read any sensitive data
  Future<String?> read({required String key}) async {
    return await _storage.read(
      key: key,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Delete specific key
  Future<void> delete({required String key}) async {
    await _storage.delete(
      key: key,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  /// Delete all data in secure storage
  Future<void> deleteAll() async {
    await _storage.deleteAll(aOptions: _androidOptions, iOptions: _iosOptions);
  }
}
