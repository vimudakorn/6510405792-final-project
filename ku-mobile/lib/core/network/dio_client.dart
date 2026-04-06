import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/auth/domain/entities/token.dart';
import 'package:mobile_app/features/auth/domain/repositories/auth_repository.dart';

import '../config/app_config.dart';
import '../storage/secure_storage.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;
  late Dio _dio;
  final SecureStorage _secureStorage = SecureStorage();
  bool _isRefreshing = false;

  /// Called after access token is successfully refreshed (e.g. on 401). Register here to
  /// notify the socket client to reconnect with the new token.
  void Function()? onTokenRefreshed;

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig().baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _setupInterceptors();
  }

  Dio get dio => _dio;

  void _setupInterceptors() {
    // _dio.interceptors.add(
    //   LogInterceptor(
    //     requestBody: kDebugMode,
    //     responseBody: kDebugMode,
    //     logPrint: (obj) => kDebugMode ? debugPrint(obj.toString()) : null,
    //   ),
    // );

    // Add authentication interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Skip adding access token if Authorization header is already set
          // This allows /auth/token endpoint to use refresh token in header
          if (!options.headers.containsKey('Authorization')) {
            // Add access token to request headers if available
            final token = await _secureStorage.getToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // Handle refresh token logic if 401 Unauthorized
          if (error.response?.statusCode == 401 && !_isRefreshing) {
            _isRefreshing = true;
            try {
              final refreshToken = await _secureStorage.getRefreshToken();
              if (refreshToken != null && refreshToken.isNotEmpty) {
                // Call refresh token API
                final refreshResponse = await _refreshToken(refreshToken);
                if (refreshResponse != null &&
                    refreshResponse['token'] != null) {
                  final newAccess = refreshResponse['token'] as String;
                  final newRefresh = refreshResponse['refreshToken'] as String?;
                  final persistResult = await sl<AuthRepository>().persistToken(
                    Token(
                      accessToken: newAccess,
                      refreshToken:
                          (newRefresh != null && newRefresh.isNotEmpty)
                          ? newRefresh
                          : refreshToken,
                    ),
                  );
                  if (!persistResult.isSuccess) {
                    await _secureStorage.clearAuthData();
                    _isRefreshing = false;
                    return handler.next(error);
                  }

                  // Retry original request with new token (persistToken saved + onTokenRefreshed)
                  final token = await _secureStorage.getToken();
                  error.requestOptions.headers['Authorization'] =
                      'Bearer $token';

                  final response = await _dio.fetch(error.requestOptions);
                  _isRefreshing = false;
                  return handler.resolve(response);
                }
              } else {
                // No refresh token available, clear auth data
                await _secureStorage.clearAuthData();
                debugPrint('No refresh token available, clearing auth data');
              }
            } catch (e) {
              debugPrint('Token refresh error: $e');
              // Clear auth data on refresh error
              await _secureStorage.clearAuthData();
            }
            _isRefreshing = false;
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Send refresh token to server to verify if it's still valid
  /// Sends refresh token in Authorization header as Bearer token
  /// Returns token data if refresh is successful, null otherwise
  Future<Map<String, dynamic>?> _refreshToken(String refreshToken) async {
    try {
      // Send refresh token in Authorization header
      final response = await _dio.get(
        '/api/v1/auth/token',
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data as Map<String, dynamic>;

        // Parse response in the same format as AuthRemoteDataSource
        // Response format: {header: {...}, data: {access_token: ..., refresh_token: ...}}
        final header = responseData['header'] as Map<String, dynamic>?;
        final data = responseData['data'] as Map<String, dynamic>?;

        // Check if response is successful (statusCode 200, 201, or 204) and has data
        if (header != null && data != null) {
          final statusCode = header['statusCode'] as int?;
          if (statusCode != null &&
              (statusCode == 200 || statusCode == 201 || statusCode == 204)) {
            // Extract tokens from data
            final accessToken = data['access_token'] as String?;
            final newRefreshToken = data['refresh_token'] as String?;

            if (accessToken != null) {
              return {
                'token': accessToken,
                'refreshToken': newRefreshToken ?? refreshToken,
              };
            }
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error refreshing token: $e');
      return null;
    }
  }

  // Helper methods for common requests
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
