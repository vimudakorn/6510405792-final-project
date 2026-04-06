/// User template type enumeration
///
/// Represents the template/view mode for the user interface:
/// - [UserTemplateType.user]: User template/view
/// - [UserTemplateType.store]: Store template/view
/// - [UserTemplateType.admin]: Admin template/view
/// - [UserTemplateType.rider]: Rider template/view
enum UserTemplateType {
  /// User template/view
  user('user'),

  /// Store template/view
  store('store'),

  /// Admin template/view
  admin('admin'),

  /// Rider template/view
  rider('rider');

  const UserTemplateType(this.value);

  /// The string value of the template type
  final String value;

  /// Display name in Thai
  String get displayName {
    switch (this) {
      case UserTemplateType.user:
        return 'ผู้ใช้';
      case UserTemplateType.store:
        return 'ร้านค้า';
      case UserTemplateType.admin:
        return 'แอดมิน';
      case UserTemplateType.rider:
        return 'ไรเดอร์';
    }
  }

  /// Creates a [UserTemplateType] from a string value
  ///
  /// Returns `null` if the value is not a valid template type
  static UserTemplateType? fromString(String? value) {
    if (value == null) return null;

    for (final type in UserTemplateType.values) {
      if (type.value == value) {
        return type;
      }
    }
    return null;
  }

  /// Checks if the string value is a valid template type
  static bool isValid(String? value) {
    return fromString(value) != null;
  }

  /// Returns all valid template type string values
  static List<String> allValues() {
    return UserTemplateType.values.map((e) => e.value).toList();
  }
}
