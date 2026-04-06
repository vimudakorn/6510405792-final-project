import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/providers/refresh_role_info_helper.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:mobile_app/features/profile/domain/requests/update_profile_request.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_edit_controller.g.dart';

class ProfileSaveResult {
  const ProfileSaveResult._({
    required this.isSuccess,
    this.errorMessage,
    this.uploadWarning,
  });

  const ProfileSaveResult.success({String? uploadWarning})
    : this._(isSuccess: true, uploadWarning: uploadWarning);

  const ProfileSaveResult.failure(String message)
    : this._(isSuccess: false, errorMessage: message);

  final bool isSuccess;
  final String? errorMessage;
  final String? uploadWarning;
}

@riverpod
class ProfileEditController extends _$ProfileEditController {
  @override
  void build() {}

  Future<ProfileSaveResult> save({
    required UpdateProfileRequest request,
    String? imagePath,
    String? originalImagePath,
  }) async {
    final repo = sl<ProfileRepository>();
    final body = request.toJson();

    final shouldDeleteRemoteImage =
        (imagePath == null || imagePath.trim().isEmpty) &&
        (originalImagePath != null && originalImagePath.trim().isNotEmpty);
    if (body.isEmpty &&
        (imagePath == null || !isDeviceLocalImagePath(imagePath)) &&
        !shouldDeleteRemoteImage) {
      return const ProfileSaveResult.failure('ไม่มีการเปลี่ยนแปลง');
    }

    if (body.isNotEmpty) {
      final updateResult = await repo.updateProfileInfo(request);
      if (updateResult.isFailure) {
        return ProfileSaveResult.failure(updateResult.failure.userMessage);
      }
    }

    String? uploadWarning;
    if (imagePath != null && isDeviceLocalImagePath(imagePath)) {
      final pathForUpload = deviceLocalImagePathForFile(imagePath);
      final uploadResult = await repo.uploadProfileImage(pathForUpload);
      if (uploadResult.isFailure) {
        uploadWarning = uploadResult.failure.userMessage;
      }
    }
    if (shouldDeleteRemoteImage) {
      final deleteResult = await repo.deleteProfileImage();
      if (deleteResult.isFailure) {
        uploadWarning = deleteResult.failure.userMessage;
      }
    }

    await refreshAllRoleInfos(ref);

    return ProfileSaveResult.success(uploadWarning: uploadWarning);
  }
}
