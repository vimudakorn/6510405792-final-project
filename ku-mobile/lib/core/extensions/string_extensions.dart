import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';

/// Extension methods for String
extension StringExtensions on String {
  // Validation

  /// Check if string is a valid email
  bool get isValidEmail {
    return RegExp(
      r'''^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'''
      r'''[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$''',
    ).hasMatch(this);
  }

  /// Check if string is a valid Thai phone number
  bool get isValidThaiPhone {
    final cleaned = replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final mobileRegex = RegExp(r'^0[689]\d{8}$');
    final landlineRegex = RegExp(r'^0[2357]\d{7,8}$');
    return mobileRegex.hasMatch(cleaned) || landlineRegex.hasMatch(cleaned);
  }

  /// Check if string is a valid URL
  bool get isValidUrl {
    return Uri.tryParse(this)?.hasAbsolutePath ?? false;
  }

  /// Check if string contains only numbers
  bool get isNumeric {
    return RegExp(r'^[0-9]+$').hasMatch(this);
  }

  /// Check if string contains only letters
  bool get isAlpha {
    return RegExp(r'^[a-zA-Z]+$').hasMatch(this);
  }

  /// Check if string contains only letters and numbers
  bool get isAlphanumeric {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(this);
  }

  // Formatting

  /// Capitalize first letter
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalize each word
  String capitalizeWords() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  /// Convert to title case
  String toTitleCase() {
    return capitalizeWords();
  }

  /// Truncate string to maxLength
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}$ellipsis';
  }

  /// Remove extra spaces
  String removeExtraSpaces() {
    return trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Remove all spaces
  String removeSpaces() {
    return replaceAll(' ', '');
  }

  /// Reverse string
  String reverse() {
    return split('').reversed.join();
  }

  // Parsing

  /// Try to parse as int
  int? toIntOrNull() {
    return int.tryParse(this);
  }

  /// Try to parse as double
  double? toDoubleOrNull() {
    return double.tryParse(this);
  }

  /// Parse as int with default value
  int toInt([int defaultValue = 0]) {
    return int.tryParse(this) ?? defaultValue;
  }

  /// Parse as double with default value
  double toDouble([double defaultValue = 0.0]) {
    return double.tryParse(this) ?? defaultValue;
  }

  // Checks

  /// Check if string is null or empty
  bool get isNullOrEmpty => isEmpty;

  /// Check if string is not null and not empty
  bool get isNotNullOrEmpty => isNotEmpty;

  /// Check if string contains only whitespace
  bool get isBlank => trim().isEmpty;

  /// Check if string is not blank
  bool get isNotBlank => trim().isNotEmpty;

  // Thai language helpers

  /// Check if string contains Thai characters
  bool get containsThai {
    return RegExp(r'[\u0E00-\u0E7F]').hasMatch(this);
  }

  /// Check if string contains only Thai characters
  bool get isOnlyThai {
    return RegExp(r'^[\u0E00-\u0E7F\s]+$').hasMatch(this);
  }

  // File and path helpers

  /// Get file extension
  String get fileExtension {
    final lastDot = lastIndexOf('.');
    return lastDot != -1 ? substring(lastDot + 1) : '';
  }

  /// Get file name from path
  String get fileName {
    final lastSlash = lastIndexOf('/');
    return lastSlash != -1 ? substring(lastSlash + 1) : this;
  }

  /// Get file name without extension
  String get fileNameWithoutExtension {
    final name = fileName;
    final lastDot = name.lastIndexOf('.');
    return lastDot != -1 ? name.substring(0, lastDot) : name;
  }

  // Price formatting

  /// Format as Thai Baht currency with comma (e.g. 1,234.56 Baht)
  String toThaiCurrency() {
    final amount = toDoubleOrNull();
    if (amount == null) return this;
    return formatCurrency(amount);
  }

  // Masking

  /// Mask email (show first 3 chars and domain)
  String maskEmail() {
    if (!isValidEmail) return this;
    final parts = split('@');
    if (parts.length != 2) return this;

    final local = parts[0];
    final domain = parts[1];

    if (local.length <= 3) {
      return '${'*' * local.length}@$domain';
    }

    return '${local.substring(0, 3)}${'*' * (local.length - 3)}@$domain';
  }

  /// Mask phone number (show last 4 digits)
  String maskPhone() {
    if (length < 4) return this;
    return '${'*' * (length - 4)}${substring(length - 4)}';
  }

  /// Mask credit card (show last 4 digits)
  String maskCard() {
    if (length < 4) return this;
    return '${'**** ' * ((length - 4) ~/ 4)}${substring(length - 4)}';
  }

  // DateTime parsing and formatting

  /// Parse ISO8601 string and format as time (HH:mm)
  /// Returns the original string if parsing fails
  String toTimeString() {
    try {
      final dateTime = DateTimeUtils.parseUtc(this);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return this;
    }
  }
}
