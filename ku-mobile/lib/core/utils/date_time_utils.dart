import 'package:intl/intl.dart';

class DateTimeUtils {
  static String formatTimestamp(DateTime timestamp) {
    final local = timestamp.toLocal();
    final now = DateTime.now();
    final difference = now.difference(local);

    if (difference.inDays > 0) {
      return '${difference.inDays} วันที่แล้ว';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ชั่วโมงที่แล้ว';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} นาทีที่แล้ว';
    } else {
      return 'เมื่อสักครู่';
    }
  }

  /// Format date with relative time (e.g., "just now", "5 minutes ago", "yesterday", "dd/MM/yyyy")
  static String formatRelativeDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final now = DateTime.now();
    final difference = now.difference(local);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'เมื่อสักครู่';
        }
        return '${difference.inMinutes} นาทีที่แล้ว';
      }
      return '${difference.inHours} ชั่วโมงที่แล้ว';
    } else if (difference.inDays == 1) {
      return 'เมื่อวาน';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} วันที่แล้ว';
    } else {
      return DateFormat('dd/MM/yyyy').format(local);
    }
  }

  // static String formatTime(DateTime timestamp) {
  //   return DateFormat('HH:mm').format(timestamp);
  // }

  /// Format order history date: "d MMM yy, HH:mm" in Thai locale (e.g. "28 Feb 69, 02:56" with Thai month abbreviation).
  static String formatOrderHistoryDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    const thaiMonthsShort = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
    ];
    final day = local.day;
    final month = thaiMonthsShort[local.month - 1];
    final yearShort = (local.year + 543) % 100;
    final time = DateFormat('HH:mm').format(local);
    return '$day $month $yearShort, $time';
  }

  /// Format order created date: "d MMM yy HH:mm" in Thai locale (e.g. "1 Feb 69 18:28")
  static String formatOrderCreatedAt(DateTime dateTime) {
    final local = dateTime.toLocal();
    final thaiMonthsShort = [
      'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
      'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
    ];
    final day = local.day;
    final month = thaiMonthsShort[local.month - 1];
    final yearShort = (local.year + 543) % 100; // Buddhist Era 2-digit
    final time = DateFormat('HH:mm').format(local);
    return '$day $month $yearShort $time';
  }

  static String formatDate(DateTime timestamp) {
    final local = timestamp.toLocal();
    final thaiDays = ['อา', 'จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส'];
    final thaiMonths = [
      'มกราคม',
      'กุมภาพันธ์',
      'มีนาคม',
      'เมษายน',
      'พฤษภาคม',
      'มิถุนายน',
      'กรกฎาคม',
      'สิงหาคม',
      'กันยายน',
      'ตุลาคม',
      'พฤศจิกายน',
      'ธันวาคม',
    ];

    final dayOfWeek = thaiDays[local.weekday % 7];
    final day = local.day;
    final month = thaiMonths[local.month - 1];
    final year = local.year + 543; // Convert to Buddhist Era

    return '$dayOfWeek. $day $month $year';
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    final local1 = date1.toLocal();
    final local2 = date2.toLocal();
    return local1.year == local2.year &&
        local1.month == local2.month &&
        local1.day == local2.day;
  }

  static List<DateTime> getUniqueDates(List<DateTime> timestamps) {
    final uniqueDates = <DateTime>[];
    for (final timestamp in timestamps) {
      final local = timestamp.toLocal();
      final date = DateTime(local.year, local.month, local.day);
      if (!uniqueDates.any((d) => isSameDay(d, date))) {
        uniqueDates.add(date);
      }
    }
    return uniqueDates..sort((a, b) => b.compareTo(a)); // Sort descending
  }

  /// Format order date/time as "dd/MM/yyyy | HH:mm" from an existing instant.
  /// Prefer this over round-tripping through ISO strings when you already have
  /// a parsed [DateTime].
  static String formatOrderLocalDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final dateFormat = DateFormat('dd/MM/yyyy');
    final timeFormat = DateFormat('HH:mm');
    return '${dateFormat.format(local)} | ${timeFormat.format(local)}';
  }

  /// Format UTC date string as "dd/MM/yyyy | HH:mm" in local time
  static String formatOrderDateTimeFromUtc(String dateString) {
    return formatOrderLocalDateTime(parseUtc(dateString));
  }

  /// True if [s] already carries an explicit UTC marker or numeric offset (ISO-8601).
  static bool _hasExplicitTimeZoneIndicator(String s) {
    final t = s.trim();
    if (t.isEmpty) return false;
    final lower = t.toLowerCase();
    if (lower.endsWith('z')) return true;
    final tIdx = lower.indexOf('t');
    if (tIdx == -1) return false;
    final afterT = t.substring(tIdx + 1);
    if (afterT.contains('+')) return true;
    // Trailing negative offset: ...12:00:00-05:00 or ...12:00:00.000-05:00
    if (RegExp(r'-\d{2}:\d{2}$').hasMatch(afterT)) return true;
    if (RegExp(r'-\d{4}$').hasMatch(afterT)) return true;
    return false;
  }

  /// Parse API date strings and return a [DateTime] suitable for display with
  /// [toLocal()] / formatting helpers.
  ///
  /// - If the string has `Z` or a numeric offset (`+07:00`, `-05:00`, etc.),
  ///   it is parsed as that instant and converted with [toLocal].
  /// - If there is **no** timezone (common for backends that emit "wall clock"
  ///   time in Thailand without `Z`), [DateTime.parse] treats it as **device
  ///   local** time — do not append `Z`, or values shift by +7h in ICT.
  static DateTime parseUtc(String dateString) {
    if (dateString.trim().isEmpty) return DateTime.now();

    // Clean up string: trim and replace multiple spaces with single space
    var normalized = dateString.trim().replaceAll(RegExp(r'\s+'), ' ');

    // Replace space with T to ensure ISO 8601 format
    if (normalized.contains(' ')) {
      normalized = normalized.replaceAll(' ', 'T');
    }

    try {
      if (_hasExplicitTimeZoneIndicator(normalized)) {
        return DateTime.parse(normalized).toLocal();
      }
      return DateTime.parse(normalized);
    } catch (e) {
      try {
        return DateTime.parse(dateString.trim());
      } catch (_) {
        return DateTime.now();
      }
    }
  }
}
