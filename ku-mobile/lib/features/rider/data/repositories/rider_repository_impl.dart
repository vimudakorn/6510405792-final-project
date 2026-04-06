import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/rider/data/datasources/rider_remote_datasource.dart';
import 'package:mobile_app/features/rider/domain/entities/rider_detail.dart';
import 'package:mobile_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_app/features/rider/domain/repositories/rider_repository.dart';

class RiderRepositoryImpl implements RiderRepository {
  final RiderRemoteDataSource _remoteDataSource;
  final AuthRepository _authRepository;

  RiderRepositoryImpl({
    required RiderRemoteDataSource remoteDataSource,
    required AuthRepository authRepository,
  }) : _remoteDataSource = remoteDataSource,
       _authRepository = authRepository;

  @override
  Future<Result<RiderDetail>> getRiderInfo() async {
    try {
      final response = await _remoteDataSource.getRiderInfo();

      if (response.isSuccess && response.data != null) {
        return Result.success(response.data!.toEntity());
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load rider info',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to load rider info: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> uploadRiderImage({required String filePath}) async {
    try {
      final response = await _remoteDataSource.uploadRiderImage(
        filePath: filePath,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to upload rider image',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to upload rider image: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteRiderImage() async {
    try {
      final response = await _remoteDataSource.deleteRiderImage();
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete rider image',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to delete rider image: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> registerRider({
    required String studentCardFrontPath,
    required String studentCardBackPath,
    required String firstName,
    required String lastName,
    required String studentId,
    required String faculty,
    required String department,
  }) async {
    try {
      final apiResult = await _remoteDataSource.registerRider(
        studentCardFrontPath: studentCardFrontPath,
        studentCardBackPath: studentCardBackPath,
        firstName: firstName,
        lastName: lastName,
        studentId: studentId,
        faculty: faculty,
        department: department,
      );
      final inline = apiResult.inlineTokens;
      if (inline != null) {
        final persist = await _authRepository.persistToken(inline.toEntity());
        if (persist.isFailure) {
          return Result.failure(persist.failure);
        }
      }
      return Result.success(null);
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on ValidationException catch (e) {
      return Result.failure(Failure.validation(message: e.message));
    } on PermissionException catch (e) {
      return Result.failure(Failure.permission(message: e.message));
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to register rider: ${e.toString()}',
        ),
      );
    }
  }
}
