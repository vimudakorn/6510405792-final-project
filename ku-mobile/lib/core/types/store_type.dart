/// Store type enumeration
///
/// Represents the type of service a store provides:
/// - [StoreType.deliveryOnly]: Store only provides delivery service
/// - [StoreType.pickupOnly]: Store only provides pick-up service
/// - [StoreType.both]: Store provides both delivery and pick-up services
enum StoreType {
  /// Store only provides delivery service
  deliveryOnly('delivery-only'),

  /// Store only provides pick-up service
  pickupOnly('pick-up-only'),

  /// Store provides both delivery and pick-up services
  both('both');

  const StoreType(this.value);

  /// The string value of the store type (matches backend API)
  final String value;

  /// Creates a [StoreType] from a string value
  ///
  /// Returns `null` if the value is not a valid store type
  static StoreType? fromString(String? value) {
    if (value == null) return null;

    for (final type in StoreType.values) {
      if (type.value == value) {
        return type;
      }
    }
    return null;
  }

  /// Checks if the string value is a valid store type
  static bool isValid(String? value) {
    return fromString(value) != null;
  }

  /// Returns all valid store type string values
  static List<String> allValues() {
    return StoreType.values.map((e) => e.value).toList();
  }

  /// Display label for the store type
  String get displayLabel {
    switch (this) {
      case StoreType.deliveryOnly:
        return 'Delivery';
      case StoreType.pickupOnly:
        return 'Pick-up';
      case StoreType.both:
        return 'Delivery & Pick-up';
    }
  }
}

