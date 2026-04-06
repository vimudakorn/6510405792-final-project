/// Extension methods for DateTime
extension DateTimeExtensions on DateTime {
  // Thai formatting

  /// Format as Thai locale date (e.g. 15 Jan 2567)
  String toThaiFormat() {
    final local = toLocal();
    final thaiMonths = [
      'ม.ค.',
      'ก.พ.',
      'มี.ค.',
      'เม.ย.',
      'พ.ค.',
      'มิ.ย.',
      'ก.ค.',
      'ส.ค.',
      'ก.ย.',
      'ต.ค.',
      'พ.ย.',
      'ธ.ค.',
    ];
    return '${local.day} ${thaiMonths[local.month - 1]} ${local.year + 543}';
  }

  /// Format as Thai date with full month name
  String toThaiLongFormat() {
    final local = toLocal();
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
    return '${local.day} ${thaiMonths[local.month - 1]} ${local.year + 543}';
  }

  /// Format as Thai locale date and time (e.g. 15 Jan 2567 14:30)
  String toThaiDateTime() {
    final local = toLocal();
    return '${local.toThaiFormat()} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  // Standard formatting

  /// Format as date (2024-01-15)
  String toDateString() {
    final local = toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }

  /// Format as time (14:30:00)
  String toTimeString() {
    final local = toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}:'
        '${local.second.toString().padLeft(2, '0')}';
  }

  /// Format as datetime (2024-01-15 14:30:00)
  String toDateTimeString() {
    return '${toDateString()} ${toTimeString()}';
  }

  /// Format as short time (14:30)
  String toShortTimeString() {
    final local = toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  // Checks

  /// Check if date is today
  bool isToday() {
    final now = DateTime.now();
    final local = toLocal();
    return local.year == now.year && local.month == now.month && local.day == now.day;
  }

  /// Check if date is yesterday
  bool isYesterday() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final local = toLocal();
    return local.year == yesterday.year &&
        local.month == yesterday.month &&
        local.day == yesterday.day;
  }

  /// Check if date is tomorrow
  bool isTomorrow() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final local = toLocal();
    return local.year == tomorrow.year &&
        local.month == tomorrow.month &&
        local.day == tomorrow.day;
  }

  /// Check if date is in the past
  bool isPast() {
    return isBefore(DateTime.now());
  }

  /// Check if date is in the future
  bool isFuture() {
    return isAfter(DateTime.now());
  }

  /// Check if date is within the same day as another date
  bool isSameDay(DateTime other) {
    final local = toLocal();
    final otherLocal = other.toLocal();
    return local.year == otherLocal.year &&
        local.month == otherLocal.month &&
        local.day == otherLocal.day;
  }

  /// Check if date is within the same week as another date
  bool isSameWeek(DateTime other) {
    final local = toLocal();
    final otherLocal = other.toLocal();
    final diff = local.difference(otherLocal).inDays.abs();
    return diff < 7 && local.weekday >= otherLocal.weekday;
  }

  /// Check if date is within the same month as another date
  bool isSameMonth(DateTime other) {
    final local = toLocal();
    final otherLocal = other.toLocal();
    return local.year == otherLocal.year && local.month == otherLocal.month;
  }

  /// Check if date is within the same year as another date
  bool isSameYear(DateTime other) {
    final local = toLocal();
    final otherLocal = other.toLocal();
    return local.year == otherLocal.year;
  }

  // Relative time

  /// Get relative time string (e.g. "just now", "5 minutes ago", etc.)
  String timeAgo() {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inSeconds < 60) {
      return 'เมื่อสักครู่';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} นาทีที่แล้ว';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ชั่วโมงที่แล้ว';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} วันที่แล้ว';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks สัปดาห์ที่แล้ว';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months เดือนที่แล้ว';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years ปีที่แล้ว';
    }
  }

  /// Get relative time string for future dates
  String timeUntil() {
    final now = DateTime.now();
    final difference = this.difference(now);

    if (difference.inSeconds < 0) {
      return timeAgo();
    }

    if (difference.inSeconds < 60) {
      return 'อีกสักครู่';
    } else if (difference.inMinutes < 60) {
      return 'อีก ${difference.inMinutes} นาที';
    } else if (difference.inHours < 24) {
      return 'อีก ${difference.inHours} ชั่วโมง';
    } else if (difference.inDays < 7) {
      return 'อีก ${difference.inDays} วัน';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return 'อีก $weeks สัปดาห์';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'อีก $months เดือน';
    } else {
      final years = (difference.inDays / 365).floor();
      return 'อีก $years ปี';
    }
  }

  /// Get smart date string (Today, Yesterday, or full date)
  String toSmartDateString() {
    if (isToday()) {
      return 'วันนี้';
    } else if (isYesterday()) {
      return 'เมื่อวานนี้';
    } else if (isTomorrow()) {
      return 'พรุ่งนี้';
    } else {
      return toThaiFormat();
    }
  }

  // Manipulations

  /// Add business days (skip weekends)
  DateTime addBusinessDays(int days) {
    var date = toLocal();
    var addedDays = 0;

    while (addedDays < days) {
      date = date.add(const Duration(days: 1));
      if (date.weekday != DateTime.saturday &&
          date.weekday != DateTime.sunday) {
        addedDays++;
      }
    }

    return date;
  }

  /// Get start of day (00:00:00)
  DateTime get startOfDay {
    final local = toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Get end of day (23:59:59)
  DateTime get endOfDay {
    final local = toLocal();
    return DateTime(local.year, local.month, local.day, 23, 59, 59, 999);
  }

  /// Get start of week (Monday)
  DateTime get startOfWeek {
    final local = toLocal();
    final daysFromMonday = local.weekday - DateTime.monday;
    return local.subtract(Duration(days: daysFromMonday)).startOfDay;
  }

  /// Get end of week (Sunday)
  DateTime get endOfWeek {
    final local = toLocal();
    final daysToSunday = DateTime.sunday - local.weekday;
    return local.add(Duration(days: daysToSunday)).endOfDay;
  }

  /// Get start of month
  DateTime get startOfMonth {
    final local = toLocal();
    return DateTime(local.year, local.month, 1);
  }

  /// Get end of month
  DateTime get endOfMonth {
    final local = toLocal();
    return DateTime(local.year, local.month + 1, 0, 23, 59, 59, 999);
  }

  /// Get start of year
  DateTime get startOfYear {
    final local = toLocal();
    return DateTime(local.year, 1, 1);
  }

  /// Get end of year
  DateTime get endOfYear {
    final local = toLocal();
    return DateTime(local.year, 12, 31, 23, 59, 59, 999);
  }

  /// Get number of days in month
  int get daysInMonth {
    final local = toLocal();
    return DateTime(local.year, local.month + 1, 0).day;
  }

  /// Check if leap year
  bool get isLeapYear {
    final local = toLocal();
    return local.year % 4 == 0 && (local.year % 100 != 0 || local.year % 400 == 0);
  }
}
