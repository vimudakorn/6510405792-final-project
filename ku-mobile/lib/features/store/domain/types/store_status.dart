/// Store status enumeration
///
/// Represents the current operational status of a store:
/// - [StoreStatus.open]: Store is currently open and accepting orders
/// - [StoreStatus.close]: Store is currently closed
/// - [StoreStatus.soon]: Store will open soon
enum StoreStatus {
  /// Store is currently open and accepting orders
  open('open'),

  /// Store is currently closed
  close('close'),

  /// Store will open soon
  soon('soon');

  const StoreStatus(this.value);

  /// The string value of the store status (matches backend API)
  final String value;

  /// Creates a [StoreStatus] from a string value
  ///
  /// Returns `null` if the value is not a valid store status
  static StoreStatus? fromString(String? value) {
    if (value == null) return null;

    for (final status in StoreStatus.values) {
      if (status.value == value) {
        return status;
      }
    }
    return null;
  }

  /// Checks if the string value is a valid store status
  static bool isValid(String? value) {
    return fromString(value) != null;
  }

  /// Returns all valid store status string values
  static List<String> allValues() {
    return StoreStatus.values.map((e) => e.value).toList();
  }
}
