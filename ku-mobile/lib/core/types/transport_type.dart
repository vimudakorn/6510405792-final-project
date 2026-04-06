/// Transport type enumeration
///
/// Represents the transport method for an order:
/// - [TransportType.delivery]: Delivery service
/// - [TransportType.pickup]: Pick-up service
enum TransportType {
  /// Delivery service
  delivery('delivery'),

  /// Pick-up service
  pickup('pickup');

  const TransportType(this.value);

  /// The string value of the transport type (matches backend API)
  final String value;

  /// Creates a [TransportType] from a string value
  ///
  /// Returns `null` if the value is not a valid transport type
  static TransportType? fromString(String? value) {
    if (value == null) return null;

    for (final type in TransportType.values) {
      if (type.value == value) {
        return type;
      }
    }
    return null;
  }

  /// Checks if the string value is a valid transport type
  static bool isValid(String? value) {
    return fromString(value) != null;
  }

  /// Returns all valid transport type string values
  static List<String> allValues() {
    return TransportType.values.map((e) => e.value).toList();
  }

  /// Returns the display text for this transport type
  String get displayText {
    switch (this) {
      case TransportType.delivery:
        return 'จัดส่ง';
      case TransportType.pickup:
        return 'รับที่ร้าน';
    }
  }
}

