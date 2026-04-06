import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/value_objects/email.dart';
import '../../../../core/value_objects/password.dart';
import '../entities/token.dart';
import '../repositories/auth_repository.dart';

/// Parameters for login use case
class LoginParams {
  final Email email;
  final Password password;

  LoginParams({required this.email, required this.password});

  /// Create LoginParams from raw strings with validation
  factory LoginParams.create({
    required String emailInput,
    required String passwordInput,
  }) {
    try {
      final email = Email.create(emailInput);
      final password = Password.create(passwordInput);
      return LoginParams(email: email, password: password);
    } on ValidationFailure {
      rethrow;
    } catch (e) {
      throw ValidationFailure(message: 'Invalid input: ${e.toString()}');
    }
  }
}

/// Use case for email/password login
class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  /// Execute the use case
  /// Takes raw email and password strings, validates them,
  /// and performs login through repository
  Future<Result<Token>> call({
    required String emailInput,
    required String passwordInput,
  }) async {
    try {
      // Create and validate parameters using Value Objects
      final params = LoginParams.create(
        emailInput: emailInput,
        passwordInput: passwordInput,
      );

      // Call repository with validated data
      return await repository.loginEmail(
        email: params.email.value,
        password: params.password.value,
      );
    } on ValidationFailure catch (failure) {
      // Return validation failure
      return Result.failure(failure);
    } catch (e) {
      // Unexpected error
      return Result.failure(
        Failure.unexpected(message: 'Login failed: ${e.toString()}'),
      );
    }
  }
}
