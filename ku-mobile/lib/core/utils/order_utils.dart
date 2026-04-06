import 'package:mobile_app/core/utils/date_time_utils.dart';

/// Utility functions for order-related formatting
class OrderUtils {
  /// Format order code in format: KUF-YYMMDD-000000000
  /// 
  /// [orderId] - The order ID
  /// [orderedAt] - The order date/time as DateTime
  /// 
  /// Returns formatted order code (e.g., "KUF-250218-000000123")
  static String formatOrderCode(int orderId, DateTime orderedAt) {
    final orderedAtLocal = orderedAt.toLocal();
    final orderDateStr =
        '${(orderedAtLocal.year % 100).toString().padLeft(2, '0')}${orderedAtLocal.month.toString().padLeft(2, '0')}${orderedAtLocal.day.toString().padLeft(2, '0')}';
    final orderIdPadded = orderId.toString().padLeft(9, '0');
    return 'KUF-$orderDateStr-$orderIdPadded';
  }

  /// Format order code from string date
  /// 
  /// [orderId] - The order ID
  /// [orderedAt] - The order date/time as String (UTC format)
  /// 
  /// Returns formatted order code (e.g., "KUF-250218-000000123")
  static String formatOrderCodeFromString(int orderId, String orderedAt) {
    final dateTime = DateTimeUtils.parseUtc(orderedAt);
    return formatOrderCode(orderId, dateTime);
  }
}
