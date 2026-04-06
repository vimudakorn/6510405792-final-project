import 'package:reactive_forms/reactive_forms.dart';

/// Validation messages utility for reactive forms
/// Provides reusable validation messages that can be used across the app
class ValidationMessages {
  /// Get default validation messages for a field
  ///
  /// [fieldLabel] - The label of the field (e.g., 'Email', 'Password')
  /// [minLength] - Optional minimum length for minLength validation message
  ///
  /// Returns a map of validation messages
  static Map<String, ValidationMessageFunction> defaultMessages({
    required String fieldLabel,
    int? minLength,
  }) {
    return {
      ValidationMessage.required: (_) => 'โปรดกรอก$fieldLabel',
      ValidationMessage.email: (_) => 'รูปแบบอีเมลไม่ถูกต้อง',
      if (minLength != null)
        ValidationMessage.minLength: (_) =>
            '$fieldLabelต้องมีอย่างน้อย $minLength ตัวอักษร',
    };
  }

  /// Get validation messages for email field
  static Map<String, ValidationMessageFunction> email({
    String fieldLabel = 'อีเมล',
  }) {
    return {
      ValidationMessage.required: (_) => 'โปรดกรอก$fieldLabel',
      ValidationMessage.email: (_) => 'รูปแบบอีเมลไม่ถูกต้อง',
    };
  }

  /// Get validation messages for password field
  static Map<String, ValidationMessageFunction> password({
    String fieldLabel = 'รหัสผ่าน',
    int minLength = 6,
  }) {
    return {
      ValidationMessage.required: (_) => 'โปรดกรอก$fieldLabel',
      ValidationMessage.minLength: (_) =>
          '$fieldLabelต้องมีอย่างน้อย $minLength ตัวอักษร',
    };
  }

  /// Get validation messages for required field only
  static Map<String, ValidationMessageFunction> required({
    required String fieldLabel,
  }) {
    return {ValidationMessage.required: (_) => 'โปรดกรอก$fieldLabel'};
  }

  /// Get validation messages for text field with min/max length
  static Map<String, ValidationMessageFunction> text({
    required String fieldLabel,
    int? minLength,
    int? maxLength,
  }) {
    final messages = <String, ValidationMessageFunction>{
      ValidationMessage.required: (_) => 'โปรดกรอก$fieldLabel',
    };

    if (minLength != null) {
      messages[ValidationMessage.minLength] = (_) =>
          '$fieldLabelต้องมีอย่างน้อย $minLength ตัวอักษร';
    }

    if (maxLength != null) {
      messages[ValidationMessage.maxLength] = (_) =>
          '$fieldLabelต้องไม่เกิน $maxLength ตัวอักษร';
    }

    return messages;
  }

  /// Get validation messages for number field
  static Map<String, ValidationMessageFunction> number({
    required String fieldLabel,
    num? min,
    num? max,
  }) {
    final messages = <String, ValidationMessageFunction>{
      ValidationMessage.required: (_) => 'โปรดกรอก$fieldLabel',
      ValidationMessage.number: (_) => '$fieldLabelต้องเป็นตัวเลข',
    };

    if (min != null) {
      messages[ValidationMessage.min] = (_) =>
          '$fieldLabelต้องมีค่าอย่างน้อย $min';
    }

    if (max != null) {
      messages[ValidationMessage.max] = (_) =>
          '$fieldLabelต้องมีค่าไม่เกิน $max';
    }

    return messages;
  }

  /// Get validation messages for phone number field
  static Map<String, ValidationMessageFunction> phone({
    String fieldLabel = 'เบอร์โทรศัพท์',
  }) {
    return {
      ValidationMessage.required: (_) => 'โปรดกรอก$fieldLabel',
      ValidationMessage.pattern: (_) => 'รูปแบบ$fieldLabelไม่ถูกต้อง',
    };
  }
}
