import 'package:freezed_annotation/freezed_annotation.dart';
import '../constants/app_constants.dart';
import '../error/failures.dart';

part 'password.freezed.dart';

/// Password value object with validation
@freezed
class Password with _$Password {
  const factory Password(String value) = _Password;
  
  const Password._();
  
  /// Factory constructor with validation
  factory Password.create(String input) {
    if (input.isEmpty) {
      throw ValidationFailure(message: 'Password cannot be empty');
    }
    
    if (input.length < AppConstants.minPasswordLength) {
      throw ValidationFailure(
        message: 'Password must be at least ${AppConstants.minPasswordLength} characters',
      );
    }
    
    if (input.length > AppConstants.maxPasswordLength) {
      throw ValidationFailure(
        message: 'Password must not exceed ${AppConstants.maxPasswordLength} characters',
      );
    }
    
    return Password(input);
  }
  
  /// Check if password is strong
  bool get isStrong {
    return hasUppercase && hasLowercase && hasDigits && hasSpecialChars;
  }
  
  /// Check if password has uppercase letters
  bool get hasUppercase => value.contains(RegExp(r'[A-Z]'));
  
  /// Check if password has lowercase letters
  bool get hasLowercase => value.contains(RegExp(r'[a-z]'));
  
  /// Check if password has digits
  bool get hasDigits => value.contains(RegExp(r'[0-9]'));
  
  /// Check if password has special characters
  bool get hasSpecialChars => value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  
  /// Calculate password strength (0-4)
  int get strength {
    int score = 0;
    if (hasUppercase) score++;
    if (hasLowercase) score++;
    if (hasDigits) score++;
    if (hasSpecialChars) score++;
    return score;
  }
  
  /// Get password strength description
  String get strengthDescription {
    switch (strength) {
      case 0:
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return 'Unknown';
    }
  }
}

