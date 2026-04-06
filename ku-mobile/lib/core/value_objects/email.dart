import 'package:freezed_annotation/freezed_annotation.dart';
import '../error/failures.dart';

part 'email.freezed.dart';

/// Email value object with validation
@freezed
class Email with _$Email {
  const factory Email(String value) = _Email;

  const Email._();

  /// Factory constructor with validation
  factory Email.create(String input) {
    final trimmed = input.trim().toLowerCase();

    if (trimmed.isEmpty) {
      throw ValidationFailure(message: 'Email cannot be empty');
    }

    if (!_isValidFormat(trimmed)) {
      throw ValidationFailure(message: 'Invalid email format');
    }

    return Email(trimmed);
  }

  /// Validate email format
  static bool _isValidFormat(String email) {
    // RFC 5322 compliant email regex (simplified)
    final emailRegex = RegExp(
      r'''^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'''
      r'''[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$''',
    );
    return emailRegex.hasMatch(email);
  }

  /// Check if email is valid (static method for quick validation)
  static bool isValid(String email) {
    return _isValidFormat(email.trim().toLowerCase());
  }

  /// Get domain from email
  String get domain {
    final parts = value.split('@');
    return parts.length == 2 ? parts[1] : '';
  }

  /// Get local part (before @)
  String get localPart {
    final parts = value.split('@');
    return parts.isNotEmpty ? parts[0] : '';
  }
}
