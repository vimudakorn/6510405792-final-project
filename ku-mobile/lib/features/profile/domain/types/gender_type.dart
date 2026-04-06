/// Gender type enumeration
///
/// Represents the gender of a user:
/// - [GenderType.male]: Male
/// - [GenderType.female]: Female
/// - [GenderType.other]: Other
enum GenderType {
  /// Male
  male('male'),

  /// Female
  female('female'),

  /// Other
  other('other');

  const GenderType(this.value);

  /// The string value of the gender type (matches backend API)
  final String value;

  /// Creates a [GenderType] from a string value
  ///
  /// Returns `null` if the value is not a valid gender type
  static GenderType? fromString(String? value) {
    if (value == null) return null;

    final normalized = value.trim().toLowerCase();
    for (final type in GenderType.values) {
      if (type.value == normalized) {
        return type;
      }
    }
    return null;
  }

  /// Checks if the string value is a valid gender type
  static bool isValid(String? value) {
    return fromString(value) != null;
  }

  /// Returns all valid gender type string values
  static List<String> allValues() {
    return GenderType.values.map((e) => e.value).toList();
  }
}
