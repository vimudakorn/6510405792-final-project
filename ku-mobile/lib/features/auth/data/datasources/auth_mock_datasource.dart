import 'dart:async';
import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/auth/data/datasources/auth_datasource.dart';
import 'package:mobile_app/features/auth/data/models/request/auth_google_login_request.dart';
import 'package:mobile_app/features/auth/data/models/request/auth_login_request.dart';
import 'package:mobile_app/features/auth/data/models/request/auth_register_request.dart';
import 'package:mobile_app/features/auth/data/models/response/token_response.dart';

/// Mock implementation of AuthDataSource for testing and development
class AuthMockDataSource implements AuthDataSource {
  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 500);

  // Mock user credentials for testing
  static const String _mockEmail = 'test@example.com';
  static const String _mockPassword = 'password123';

  @override
  Future<ResponseVo<TokenResponse>> login({
    required AuthLoginRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock invalid credentials
    if (request.email != _mockEmail || request.password != _mockPassword) {
      return ResponseVo<TokenResponse>(
        header: ResponseHeader(
          statusCode: 401,
          message: 'Invalid email or password',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock success response
    return ResponseVo<TokenResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Login successful',
        timestamp: DateTime.now(),
      ),
      data: TokenResponse(
        accessToken:
            'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken:
            'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
  }

  @override
  Future<ResponseVo<TokenResponse>> googleLogin({
    required AuthGoogleLoginRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock invalid id token
    if (request.idToken.isEmpty || request.idToken.length < 10) {
      return ResponseVo<TokenResponse>(
        header: ResponseHeader(
          statusCode: 401,
          message: 'Invalid Google ID token',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock success response
    return ResponseVo<TokenResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Google login successful',
        timestamp: DateTime.now(),
      ),
      data: TokenResponse(
        accessToken:
            'mock_google_access_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken:
            'mock_google_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
  }

  @override
  Future<ResponseVo<TokenResponse>> refreshToken({
    required String refreshToken,
  }) async {
    // Simulate network delay
    // await Future.delayed(_delay);

    // Very simple validation: refresh token must not be empty
    if (refreshToken.isEmpty) {
      return ResponseVo<TokenResponse>(
        header: ResponseHeader(
          statusCode: 401,
          message: 'Invalid refresh token',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock success response
    return ResponseVo<TokenResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Refresh successful',
        timestamp: DateTime.now(),
      ),
      data: TokenResponse(
        accessToken:
            'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken:
            'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
  }

  @override
  Future<ResponseVo<TokenResponse>> register({
    required AuthRegisterRequest request,
  }) async {
    // Simulate network delay
    await Future.delayed(_delay);

    // Mock validation: check if email already exists (conflict)
    if (request.email == _mockEmail) {
      return ResponseVo<TokenResponse>(
        header: ResponseHeader(
          statusCode: 409,
          message: 'Email already exists',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock validation: check required fields
    if (request.email.isEmpty ||
        request.password.isEmpty ||
        request.firstName.isEmpty ||
        request.lastName.isEmpty ||
        request.phoneNumber.isEmpty ||
        request.gender.isEmpty) {
      return ResponseVo<TokenResponse>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'All required fields must be filled',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock validation: password must be at least 6 characters
    if (request.password.length < 6) {
      return ResponseVo<TokenResponse>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Password must be at least 6 characters',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock validation: check email format
    if (!request.email.contains('@') || !request.email.contains('.')) {
      return ResponseVo<TokenResponse>(
        header: ResponseHeader(
          statusCode: 400,
          message: 'Invalid email format',
          timestamp: DateTime.now(),
        ),
        data: null,
      );
    }

    // Mock success response (tokens like real API)
    return ResponseVo<TokenResponse>(
      header: ResponseHeader(
        statusCode: 201,
        message: 'Registration successful',
        timestamp: DateTime.now(),
      ),
      data: TokenResponse(
        accessToken:
            'mock_register_access_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken:
            'mock_register_refresh_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
  }
}
