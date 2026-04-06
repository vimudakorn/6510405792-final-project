import 'package:intl/intl.dart';

/// Format number as Thai Baht with comma as thousand separator.
/// [amount] – value to format
/// [decimalDigits] – 0 for whole number (e.g. 1,234 Baht), 2 for decimals (e.g. 1,234.56 Baht)
String formatCurrency(
  num amount, {
  bool reverse = false,
  int decimalDigits = 2,
  bool showCurrencySymbol = true,
}) {
  final pattern = decimalDigits == 0 ? '#,##0' : '#,##0.${'0' * decimalDigits}';
  if (reverse) {
    return '${NumberFormat(pattern).format(amount)} ${showCurrencySymbol ? '฿' : ''}';
  } else {
    return '${showCurrencySymbol ? '฿' : ''}${NumberFormat(pattern).format(amount)}';
  }
}
