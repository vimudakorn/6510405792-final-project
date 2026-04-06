import 'package:mobile_app/features/profile/domain/entities/profile.dart';
import 'package:mobile_app/features/profile/domain/repositories/profile_repository.dart';

class GetProfileUsecase {
  final ProfileRepository repository;

  GetProfileUsecase(this.repository);

  Future<Profile> call() async {
    final result = await repository.getProfile();
    return result.data;
  }
}
