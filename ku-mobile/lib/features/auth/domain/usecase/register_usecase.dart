import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/value_objects/email.dart';
import '../../../../core/value_objects/password.dart';
import '../repositories/auth_repository.dart';

/// Parameters for register use case
class RegisterParams {
  final Email email;
  final Password password;
  final String firstName;
  final String lastName;
  final DateTime dob;
  final String gender;
  final String phoneNumber;
  final String? profileImagePath;

  RegisterParams({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.gender,
    required this.phoneNumber,
    this.profileImagePath,
  });

  /// Create RegisterParams from raw strings with validation
  factory RegisterParams.create({
    required String emailInput,
    required String passwordInput,
    required String firstNameInput,
    required String lastNameInput,
    required DateTime dobInput,
    required String genderInput,
    required String phoneNumberInput,
    String? profileImagePathInput,
  }) {
    try {
      final email = Email.create(emailInput);
      final password = Password.create(passwordInput);

      // Validate other fields
      if (firstNameInput.trim().isEmpty) {
        throw ValidationFailure(message: 'ชื่อไม่สามารถว่างได้');
      }
      if (lastNameInput.trim().isEmpty) {
        throw ValidationFailure(message: 'นามสกุลไม่สามารถว่างได้');
      }
      if (phoneNumberInput.trim().isEmpty) {
        throw ValidationFailure(message: 'เบอร์โทรศัพท์ไม่สามารถว่างได้');
      }
      if (genderInput.trim().isEmpty) {
        throw ValidationFailure(message: 'กรุณาเลือกเพศ');
      }

      return RegisterParams(
        email: email,
        password: password,
        firstName: firstNameInput.trim(),
        lastName: lastNameInput.trim(),
        dob: dobInput,
        gender: genderInput.trim(),
        phoneNumber: phoneNumberInput.trim(),
        profileImagePath: profileImagePathInput,
      );
    } on ValidationFailure {
      rethrow;
    } catch (e) {
      throw ValidationFailure(message: 'Invalid input: ${e.toString()}');
    }
  }
}

/// Use case for user registration
class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  /// Execute the use case
  /// Takes raw input strings, validates them,
  /// and performs registration through repository
  Future<Result<void>> call({
    required String emailInput,
    required String passwordInput,
    required String firstNameInput,
    required String lastNameInput,
    required DateTime dobInput,
    required String genderInput,
    required String phoneNumberInput,
    String? profileImagePathInput,
  }) async {
    try {
      // Create and validate parameters using Value Objects
      final params = RegisterParams.create(
        emailInput: emailInput,
        passwordInput: passwordInput,
        firstNameInput: firstNameInput,
        lastNameInput: lastNameInput,
        dobInput: dobInput,
        genderInput: genderInput,
        phoneNumberInput: phoneNumberInput,
        profileImagePathInput: profileImagePathInput,
      );

      // Call repository with validated data
      return await repository.register(
        email: params.email.value,
        password: params.password.value,
        firstName: params.firstName,
        lastName: params.lastName,
        dob: params.dob,
        gender: params.gender,
        phoneNumber: params.phoneNumber,
        profileImagePath: params.profileImagePath,
      );
    } on ValidationFailure catch (failure) {
      // Return validation failure
      return Result.failure(failure);
    } catch (e) {
      // Unexpected error
      return Result.failure(
        Failure.unexpected(message: 'Registration failed: ${e.toString()}'),
      );
    }
  }
}
