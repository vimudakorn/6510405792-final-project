import 'dart:convert';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/app_storage.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../domain/entities/profile.dart';
import '../../domain/types/gender_type.dart';

/// Local data source for profile (storage operations)
abstract class ProfileLocalDataSource {
  /// Get stored profile
  Future<Profile?> getProfile();

  /// Save profile to storage
  Future<void> saveProfile(Profile profile);

  /// Clear profile data
  Future<void> clearProfile();

  /// Check if profile exists
  Future<bool> hasProfile();
}

/// Implementation of ProfileLocalDataSource using AppStorage
class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final AppStorage _appStorage;
  static const String _profileKey = 'profile_data';

  ProfileLocalDataSourceImpl(this._appStorage);

  @override
  Future<Profile?> getProfile() async {
    try {
      final profileJson = await _appStorage.getString(_profileKey);

      // No profile stored
      if (profileJson == null || profileJson.isEmpty) {
        return null;
      }

      // Parse JSON to Profile
      final Map<String, dynamic> json = jsonDecode(profileJson);

      DateTime? parseDob(dynamic dobValue) {
        if (dobValue == null) return null;
        if (dobValue is String) {
          try {
            return DateTimeUtils.parseUtc(dobValue);
          } catch (e) {
            return null;
          }
        }
        return null;
      }

      return Profile(
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        profileImageUrl: json['profileImageUrl'] as String?,
        dob: parseDob(json['dob']),
        gender: GenderType.fromString(json['gender'] as String?),
        phoneNumber: json['phoneNumber'] as String,
        behaviorScore: (json['behaviorScore'] as num?)?.toInt(),
      );
    } catch (e) {
      throw CacheException(
        message: 'Failed to get profile from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> saveProfile(Profile profile) async {
    try {
      // Convert Profile to JSON
      final Map<String, dynamic> json = {
        'firstName': profile.firstName,
        'lastName': profile.lastName,
        'fullName': profile.fullName,
        'email': profile.email,
        'profileImageUrl': profile.profileImageUrl,
        'dob': profile.dob?.toIso8601String(),
        'gender': profile.gender?.value,
        'phoneNumber': profile.phoneNumber,
        'behaviorScore': profile.behaviorScore,
      };
      final profileJson = jsonEncode(json);

      await _appStorage.saveString(_profileKey, profileJson);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save profile to storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> clearProfile() async {
    try {
      await _appStorage.remove(_profileKey);
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear profile from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<bool> hasProfile() async {
    try {
      final profile = await _appStorage.getString(_profileKey);
      return profile != null && profile.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
