import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/profile/domain/requests/update_profile_request.dart';
import 'package:mobile_app/features/profile/domain/entities/profile.dart';

abstract class ProfileRepository {
  Future<Result<Profile>> getProfile();

  /// Get stored profile from local storage
  Future<Result<Profile?>> getStoredProfile();

  /// Save profile to local storage
  Future<Result<void>> saveProfileLocally(Profile profile);

  /// Clear profile from local storage
  Future<Result<void>> clearProfileLocally();

  Future<Result<void>> updateProfileInfo(UpdateProfileRequest request);

  Future<Result<void>> uploadProfileImage(String filePath);

  Future<Result<void>> deleteProfileImage();
}
