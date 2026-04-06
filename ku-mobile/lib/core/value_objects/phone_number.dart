import 'package:freezed_annotation/freezed_annotation.dart';
import '../error/failures.dart';

part 'phone_number.freezed.dart';

/// Phone number value object with validation (Thai phone numbers)
@freezed
class PhoneNumber with _$PhoneNumber {
  const factory PhoneNumber(String value) = _PhoneNumber;
  
  const PhoneNumber._();
  
  /// Factory constructor with validation
  factory PhoneNumber.create(String input) {
    final cleaned = _cleanPhoneNumber(input);
    
    if (cleaned.isEmpty) {
      throw ValidationFailure(message: 'Phone number cannot be empty');
    }
    
    if (!_isValidThaiPhone(cleaned)) {
      throw ValidationFailure(
        message: 'Invalid Thai phone number format',
      );
    }
    
    return PhoneNumber(cleaned);
  }
  
  /// Clean phone number (remove spaces, dashes, parentheses)
  static String _cleanPhoneNumber(String input) {
    return input.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  }
  
  /// Validate Thai phone number format
  static bool _isValidThaiPhone(String phone) {
    // Thai mobile: 06x, 08x, 09x (10 digits)
    // Thai landline: 02, 03x, 04x, 05x, 07x (9 digits with area code)
    final mobileRegex = RegExp(r'^0[689]\d{8}$');
    final landlineRegex = RegExp(r'^0[2357]\d{7,8}$');
    
    return mobileRegex.hasMatch(phone) || landlineRegex.hasMatch(phone);
  }
  
  /// Check if phone number is valid (static method)
  static bool isValid(String phone) {
    return _isValidThaiPhone(_cleanPhoneNumber(phone));
  }
  
  /// Check if it's a mobile number
  bool get isMobile {
    return value.startsWith(RegExp(r'^0[689]'));
  }
  
  /// Check if it's a landline number
  bool get isLandline {
    return value.startsWith(RegExp(r'^0[2357]'));
  }
  
  /// Format phone number (xxx-xxx-xxxx or xx-xxxx-xxxx)
  String get formatted {
    if (value.length == 10) {
      // Mobile: 0xx-xxx-xxxx
      return '${value.substring(0, 3)}-${value.substring(3, 6)}-${value.substring(6)}';
    } else if (value.length == 9) {
      // Landline: 0x-xxxx-xxxx
      return '${value.substring(0, 2)}-${value.substring(2, 6)}-${value.substring(6)}';
    }
    return value;
  }
  
  /// Get area code (for landline) or operator prefix (for mobile)
  String get prefix {
    if (value.length >= 2) {
      return value.substring(0, isMobile ? 3 : 2);
    }
    return '';
  }
}

