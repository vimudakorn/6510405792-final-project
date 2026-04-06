import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/profile/domain/requests/update_profile_request.dart';
import 'package:mobile_app/features/profile/data/models/response/profile_response.dart';

abstract class ProfileDatasource {
  Future<ResponseVo<ProfileResponse>> getProfile();

  Future<ResponseVo<void>> updateProfileInfo(UpdateProfileRequest request);

  Future<ResponseVo<void>> uploadProfileImage({required String filePath});

  Future<ResponseVo<void>> deleteProfileImage();
}
