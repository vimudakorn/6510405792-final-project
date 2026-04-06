/// Address label type enum matching backend AddressLabelType
enum AddressLabelType {
  home('home'),
  work('work'),
  other('other');

  const AddressLabelType(this.value);
  final String value;

  /// Get all valid address label types
  static List<AddressLabelType> get all => [home, work, other];

  /// Check if a string value is a valid address label type
  static AddressLabelType? fromString(String? value) {
    if (value == null) return null;
    try {
      return AddressLabelType.values.firstWhere(
        (e) => e.value == value.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get display name in Thai
  String get displayName {
    switch (this) {
      case AddressLabelType.home:
        return 'บ้าน';
      case AddressLabelType.work:
        return 'ออฟฟิศ';
      case AddressLabelType.other:
        return 'อื่นๆ';
    }
  }
}
