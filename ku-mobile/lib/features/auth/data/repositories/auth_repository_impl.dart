import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/core/services/google_sign_in_service.dart';
import 'package:mobile_app/core/storage/app_storage.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/token.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_datasource.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/request/auth_google_login_request.dart';
import '../models/request/auth_login_request.dart';
import '../models/request/auth_register_request.dart';

/// Implementation of AuthRepository
class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl({
    required AuthDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  @override
  Future<Result<Token>> loginEmail({
    required String email,
    required String password,
  }) async {
    try {
      final request = AuthLoginRequest(email: email, password: password);
      final response = await _remoteDataSource.login(request: request);

      if (response.isSuccess && response.data != null) {
        final token = response.data!.toEntity();

        // Save token to local storage
        await _localDataSource.saveToken(token);

        return Result.success(token);
      }

      return Result.failure(
        Failure.server(message: response.errorMessage ?? 'Login failed'),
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
        Failure.unexpected(message: 'Login failed: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<Token>> loginGoogle({required String idToken}) async {
    try {
      final request = AuthGoogleLoginRequest(idToken: idToken);
      final response = await _remoteDataSource.googleLogin(request: request);

      if (response.isSuccess && response.data != null) {
        final token = response.data!.toEntity();

        // Save token to local storage
        await _localDataSource.saveToken(token);

        return Result.success(token);
      }

      return Result.failure(
        Failure.server(message: response.errorMessage ?? 'Google login failed'),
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
        Failure.unexpected(message: 'Google login failed: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<Token>> refreshToken(String refreshToken) async {
    try {
      // Call refresh token on data source
      final response = await _remoteDataSource.refreshToken(
        refreshToken: refreshToken,
      );

      if (response.isSuccess && response.data != null) {
        final token = Token(
          accessToken: response.data!.accessToken,
          refreshToken: response.data!.refreshToken,
        );

        // Save new token to local storage
        await _localDataSource.saveToken(token);

        return Result.success(token);
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Token refresh failed',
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
        Failure.unexpected(message: 'Token refresh failed: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<Token?>> getStoredToken() async {
    try {
      final token = await _localDataSource.getToken();
      return Result.success(token);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to get token: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> clearToken() async {
    try {
      await _localDataSource.clearToken();
      return Result.success(null);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to clear token: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> persistToken(Token token) async {
    try {
      await _localDataSource.saveToken(token);
      sl<DioClient>().onTokenRefreshed?.call();
      return Result.success(null);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to save token: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required DateTime dob,
    required String gender,
    required String phoneNumber,
    String? profileImagePath,
  }) async {
    try {
      final request = AuthRegisterRequest(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        dob: dob,
        gender: gender,
        phoneNumber: phoneNumber,
        profileImagePath: profileImagePath,
      );

      final response = await _remoteDataSource.register(request: request);

      if (response.isSuccess) {
        if (response.data != null) {
          final saved = await persistToken(response.data!.toEntity());
          if (saved.isFailure) {
            return Result.failure(saved.failure);
          }
        }
        return Result.success(null);
      }

      return Result.failure(
        Failure.server(message: response.errorMessage ?? 'Registration failed'),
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
        Failure.unexpected(message: 'Registration failed: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      // Clear local token first
      await _localDataSource.clearToken();

      // Clear all app storage (profile, store, and other app data)
      try {
        await sl<AppStorage>().clearAll();
      } catch (e) {
        // Ignore app storage clear errors
        debugPrint('Failed to clear app storage on logout: $e');
      }

      await GoogleSignInService().signOut();

      // Try to notify server (optional, don't fail if it doesn't work)
      try {
        final remote = _remoteDataSource;
        if (remote is AuthRemoteDataSource) {
          await remote.logout();
        }
      } catch (e) {
        // Ignore server logout errors
        debugPrint('Server logout failed: $e');
      }

      return Result.success(null);
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Logout failed: ${e.toString()}'),
      );
    }
  }
}
