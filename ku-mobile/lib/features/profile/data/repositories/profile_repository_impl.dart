import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_datasource.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:mobile_app/features/profile/domain/requests/update_profile_request.dart';
import 'package:mobile_app/features/profile/domain/entities/profile.dart';
import 'package:mobile_app/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileDatasource _dataSource;
  final ProfileLocalDataSource _localDataSource;

  ProfileRepositoryImpl({
    required ProfileDatasource dataSource,
    required ProfileLocalDataSource localDataSource,
  })  : _dataSource = dataSource,
        _localDataSource = localDataSource;

  @override
  Future<Result<Profile>> getProfile() async {
    try {
      final response = await _dataSource.getProfile();

      if (response.isSuccess && response.data != null) {
        final profile = response.data!.toEntity();
        // Save to local storage
        try {
          await _localDataSource.saveProfile(profile);
        } catch (e) {
          // Ignore local storage errors, continue with success
        }
        return Result.success(profile);
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load profile',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to load profile: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<Profile?>> getStoredProfile() async {
    try {
      final profile = await _localDataSource.getProfile();
      return Result.success(profile);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to get stored profile: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveProfileLocally(Profile profile) async {
    try {
      await _localDataSource.saveProfile(profile);
      return Result.success(null);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to save profile locally: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearProfileLocally() async {
    try {
      await _localDataSource.clearProfile();
      return Result.success(null);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to clear profile locally: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> updateProfileInfo(UpdateProfileRequest request) async {
    try {
      final response = await _dataSource.updateProfileInfo(request);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update profile',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update profile: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> uploadProfileImage(String filePath) async {
    try {
      final response = await _dataSource.uploadProfileImage(filePath: filePath);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to upload profile image',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to upload profile image: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteProfileImage() async {
    try {
      final response = await _dataSource.deleteProfileImage();
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete profile image',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to delete profile image: ${e.toString()}',
        ),
      );
    }
  }
}
