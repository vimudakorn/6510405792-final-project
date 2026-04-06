import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_app/core/constants/storage_keys.dart';
import 'package:mobile_app/core/types/user_template_type.dart';

/// Storage for non-sensitive app data and user preferences
///
/// Use this for general settings and preferences that don't require
/// high-security encryption. For sensitive data like tokens or credentials,
/// use SecureStorage instead.
class AppStorage {
  static final AppStorage _instance = AppStorage._internal();
  factory AppStorage() => _instance;
  AppStorage._internal();

  // Keys for general preferences
  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _lastSyncTimeKey = 'last_sync_time';
  static const String _userSettingsKey = 'user_settings';

  /// Set onboarding status
  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompletedKey, completed);
  }

  /// Check if onboarding is completed
  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  /// Enable/disable notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsEnabledKey) ??
        true; // Default to enabled
  }

  /// Save last sync time
  Future<void> setLastSyncTime(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastSyncTimeKey, time.toIso8601String());
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timeString = prefs.getString(_lastSyncTimeKey);
    if (timeString != null) {
      return DateTime.parse(timeString).toLocal();
    }
    return null;
  }

  /// Save custom user settings as JSON string
  Future<void> saveUserSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    // Convert map to JSON string
    final jsonString = settings.toString();
    await prefs.setString(_userSettingsKey, jsonString);
  }

  /// Get custom user settings
  Future<String?> getUserSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userSettingsKey);
  }

  /// Save integer value
  Future<void> saveInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  /// Get integer value
  Future<int?> getInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }

  /// Save double value
  Future<void> saveDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, value);
  }

  /// Get double value
  Future<double?> getDouble(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key);
  }

  /// Save string value
  Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  /// Get string value
  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  /// Save boolean value
  Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  /// Get boolean value
  Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  /// Check if key exists
  Future<bool> containsKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(key);
  }

  /// Remove specific key
  Future<bool> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(key);
  }

  /// Clear all preferences
  Future<bool> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.clear();
  }

  /// Save current template type
  Future<void> saveCurrentTemplateType(UserTemplateType type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.currentTemplateType, type.value);
  }

  /// Get current template type
  Future<UserTemplateType?> getCurrentTemplateType() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(StorageKeys.currentTemplateType);
    if (value != null) {
      return UserTemplateType.fromString(value);
    }
    return null;
  }
}
