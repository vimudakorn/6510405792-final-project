import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/admin/domain/entities/admin.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';

class GetAdminInfoUsecase {
  final AdminRepository repository;

  GetAdminInfoUsecase(this.repository);

  Future<Admin> call() async {
    final result = await repository.getAdminInfo();
    return result.when(
      success: (data) => data,
      error: (failure) => throw Exception(failure.userMessage),
    );
  }
}
