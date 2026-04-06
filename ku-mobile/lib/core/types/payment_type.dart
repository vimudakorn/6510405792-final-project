/// Payment type enumeration
///
/// Represents the payment method for an order:
/// - [PaymentType.cash]: Cash payment
/// - [PaymentType.promptPay]: PromptPay payment
/// - [PaymentType.creditCard]: Credit card payment
enum PaymentType {
  /// Cash payment
  cash('cash'),

  /// PromptPay payment
  promptPay('promptpay'),

  /// Credit card payment
  creditCard('credit_card');

  const PaymentType(this.value);

  /// The string value of the payment type (matches backend API)
  final String value;

  /// Display label for UI (Thai / user-facing name)
  String get displayLabel {
    switch (this) {
      case PaymentType.cash:
        return 'เงินสด';
      case PaymentType.promptPay:
        return 'PromptPay';
      case PaymentType.creditCard:
        return 'บัตรเครดิต';
    }
  }

  /// Creates a [PaymentType] from a string value
  ///
  /// Returns `null` if the value is not a valid payment type
  static PaymentType? fromString(String? value) {
    if (value == null) return null;

    for (final type in PaymentType.values) {
      if (type.value == value) {
        return type;
      }
    }
    return null;
  }

  /// Checks if the string value is a valid payment type
  static bool isValid(String? value) {
    return fromString(value) != null;
  }

  /// Returns all valid payment type string values
  static List<String> allValues() {
    return PaymentType.values.map((e) => e.value).toList();
  }
}

