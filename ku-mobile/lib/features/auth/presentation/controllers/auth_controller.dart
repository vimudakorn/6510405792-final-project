import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/error/failures.dart'; // Import for FailureExtension
import '../../../../core/network/socket_client.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecase/check_auth_status_usecase.dart';
import '../../domain/usecase/login_google_usecase.dart';
import '../../domain/usecase/login_usecase.dart';
import '../../domain/usecase/logout_usecase.dart';
import '../../domain/usecase/refresh_token_usecase.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/template_type_provider.dart';
import '../../../../core/services/session_environment_bootstrap.dart';
import '../state/auth_state.dart';

part 'auth_controller.g.dart';

/// Auth controller using clean architecture
@riverpod
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    return const AuthState.initial();
  }

  /// Check authentication status on app start
  Future<void> checkAuthStatus() async {
    debugPrint('Checking auth status...');
    state = const AuthState.loading();

    try {
      final useCase = CheckAuthStatusUseCase(repository: sl<AuthRepository>());

      final result = await useCase();

      state = await result.when(
        success: (isAuthenticated) async {
          debugPrint('Auth check result: $isAuthenticated');
          if (isAuthenticated) {
            // Try to fetch profile data using provider
            try {
              await ref
                  .read(getProfileControllerProvider.notifier)
                  .loadProfile();
              debugPrint('Profile loaded successfully');
              return const AuthState.authenticated();
            } catch (e) {
              debugPrint('Profile fetch exception: $e');
              // If profile fetch fails, consider user as unauthenticated
              return const AuthState.unauthenticated();
            }
          } else {
            return const AuthState.unauthenticated();
          }
        },
        error: (failure) async {
          debugPrint('Auth check error: ${failure.userMessage}');
          return const AuthState.unauthenticated();
        },
      );
    } catch (e) {
      debugPrint('Auth check exception: $e');
      state = const AuthState.unauthenticated();
    }
  }

  /// Login with email and password
  Future<void> login({required String email, required String password}) async {
    if (state.isLoading) {
      debugPrint('Login already in progress');
      return;
    }

    debugPrint('Starting login...');
    state = const AuthState.loading();

    try {
      final useCase = LoginUseCase(sl<AuthRepository>());

      final result = await useCase(emailInput: email, passwordInput: password);

      if (result.isSuccess) {
        debugPrint('Login successful');
        await prepareSessionEnvironment(ref.container);
        await _loadAndCacheProfileAfterLogin();
        try {
          await sl<SocketClient>().updateAuthToken(
            role: ref.read(templateTypeProvider).value,
            accessToken: result.data.accessToken,
          );
        } catch (e) {
          debugPrint('Socket reconnect after login failed: $e');
        }
        state = const AuthState.authenticated();
        await completeSessionLocationInit(ref.container);
      } else {
        debugPrint('Login failed: ${result.failure.userMessage}');
        state = AuthState.error(result.failure.userMessage);
      }
    } catch (e) {
      debugPrint('Login exception: $e');
      state = AuthState.error('เกิดข้อผิดพลาด: ${e.toString()}');
    }
  }

  /// Login with Google
  Future<void> loginWithGoogle(String idToken) async {
    if (state.isLoading) {
      debugPrint('Login already in progress');
      return;
    }

    debugPrint('Starting Google login...');
    state = const AuthState.loading();

    try {
      final useCase = LoginGoogleUseCase(sl<AuthRepository>());

      final result = await useCase(idToken);

      if (result.isSuccess) {
        debugPrint('Google login successful');
        await prepareSessionEnvironment(ref.container);
        await _loadAndCacheProfileAfterLogin();
        try {
          await sl<SocketClient>().updateAuthToken(
            role: ref.read(templateTypeProvider).value,
            accessToken: result.data.accessToken,
          );
        } catch (e) {
          debugPrint('Socket reconnect after Google login failed: $e');
        }
        state = const AuthState.authenticated();
        await completeSessionLocationInit(ref.container);
      } else {
        debugPrint('Google login failed: ${result.failure.message}');
        state = AuthState.error(result.failure.userMessage);
      }
    } catch (e) {
      debugPrint('Google login exception: $e');
      state = AuthState.error('เกิดข้อผิดพลาดในการเข้าสู่ระบบด้วย Google');
    }
  }

  /// Logout
  Future<void> logout() async {
    debugPrint('Starting logout...');
    sl<SocketClient>().disconnect();
    state = const AuthState.loading();

    try {
      final useCase = LogoutUseCase(sl<AuthRepository>());

      final result = await useCase();

      state = result.when(
        success: (_) {
          debugPrint('Logout successful');
          return const AuthState.unauthenticated();
        },
        error: (failure) {
          debugPrint('Logout error: ${failure.userMessage}');
          // Even if logout fails, set to unauthenticated
          return const AuthState.unauthenticated();
        },
      );
    } catch (e) {
      debugPrint('Logout exception: $e');
      // Even on error, set to unauthenticated
      state = const AuthState.unauthenticated();
    }
    // Do not use ref.invalidate(templateTypeProvider): it depends on routerProvider,
    // which listens to authControllerProvider — invalidate would cause CircularDependencyError.
    await ref.read(templateTypeProvider.notifier).resetToUserTemplate();
  }

  /// Fetches profile from API and caches locally (for add-to-cart contact fields).
  /// Does not affect auth state if the request fails.
  Future<void> _loadAndCacheProfileAfterLogin() async {
    try {
      await ref.read(getProfileControllerProvider.notifier).loadProfile();
      debugPrint('Profile loaded after login');
    } catch (e) {
      debugPrint('Profile load after login failed: $e');
    }
  }

  /// Clear error message
  void clearError() {
    if (state.hasError) {
      state = const AuthState.unauthenticated();
    }
  }

  /// After email sign-up when the API returned tokens and they were persisted.
  Future<void> establishSessionAfterSignUp() async {
    try {
      await prepareSessionEnvironment(ref.container);
      await _loadAndCacheProfileAfterLogin();
      String? signUpAccessToken;
      final tokenResult = await sl<AuthRepository>().getStoredToken();
      if (tokenResult.isSuccess &&
          tokenResult.data != null &&
          tokenResult.data!.accessToken.isNotEmpty) {
        signUpAccessToken = tokenResult.data!.accessToken;
      }
      try {
        await sl<SocketClient>().updateAuthToken(
          role: ref.read(templateTypeProvider).value,
          accessToken: signUpAccessToken,
        );
      } catch (e) {
        debugPrint('Socket reconnect after sign-up failed: $e');
      }
      ref.invalidate(roleProfileProvider);
      state = const AuthState.authenticated();
    } catch (e) {
      debugPrint('establishSessionAfterSignUp exception: $e');
      state = const AuthState.authenticated();
    }
    await completeSessionLocationInit(ref.container);
  }

  /// After rider/store registration: refresh JWT when possible, invalidate role cache, reload profile.
  /// Returns true if profile reload succeeds (refresh may be skipped when server already returned new tokens).
  Future<bool> refreshSessionAfterRegistration() async {
    var profileReloadOk = false;
    try {
      final refreshResult = await RefreshTokenUseCase(sl<AuthRepository>())();
      if (refreshResult.isFailure) {
        debugPrint(
          'Refresh after registration failed: ${refreshResult.failure.userMessage}',
        );
      }
      ref.invalidate(roleProfileProvider);
      try {
        await ref.read(getProfileControllerProvider.notifier).loadProfile();
        debugPrint('Session refreshed after registration');
        profileReloadOk = true;
      } catch (e) {
        debugPrint('Profile reload after registration flow failed: $e');
      }
    } catch (e) {
      debugPrint('refreshSessionAfterRegistration exception: $e');
    } finally {
      await ref.read(templateTypeProvider.notifier).resetToUserTemplate();
    }
    return profileReloadOk;
  }
}
