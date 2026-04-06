import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/error/failures.dart'; // Import for FailureExtension
import '../../../../core/providers/auth_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecase/register_usecase.dart';
import '../state/register_state.dart';

part 'register_controller.g.dart';

/// Register controller for handling user registration
@riverpod
class RegisterController extends _$RegisterController {
  @override
  RegisterState build() {
    return const RegisterState.initial();
  }

  /// Register with email and password
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required DateTime dob,
    required String gender,
    required String phoneNumber,
    String? profileImagePath,
  }) async {
    if (state.isLoading) {
      debugPrint('Registration already in progress');
      return;
    }

    debugPrint('Starting registration...');
    state = const RegisterState.loading();

    try {
      final useCase = RegisterUseCase(sl<AuthRepository>());

      final result = await useCase(
        emailInput: email,
        passwordInput: password,
        firstNameInput: firstName,
        lastNameInput: lastName,
        dobInput: dob,
        genderInput: gender,
        phoneNumberInput: phoneNumber,
        profileImagePathInput: profileImagePath,
      );

      if (result.isSuccess) {
        debugPrint('Registration successful');
        final tokenResult = await sl<AuthRepository>().getStoredToken();
        final token = tokenResult.when(
          success: (t) => t,
          error: (_) => null,
        );
        if (token != null && token.accessToken.isNotEmpty) {
          await ref
              .read(authControllerProvider.notifier)
              .establishSessionAfterSignUp();
        }
        state = const RegisterState.success();
      } else {
        debugPrint('Registration failed: ${result.failure.userMessage}');
        state = RegisterState.error(result.failure.userMessage);
      }
    } catch (e) {
      debugPrint('Registration exception: $e');
      state = RegisterState.error('เกิดข้อผิดพลาด: ${e.toString()}');
    }
  }

  /// Clear error message
  void clearError() {
    if (state.hasError) {
      state = const RegisterState.initial();
    }
  }

  /// Reset state to initial
  void reset() {
    state = const RegisterState.initial();
  }
}
