import 'dart:math' as math;

/// Shared utils for store delivery time estimation.
///
/// Used by store list card and recommend store scroll bar.
class DeliveryTimeUtils {
  DeliveryTimeUtils._();

  /// Minutes per km (estimated delivery time from distance).
  static const double minutesPerKm = 2.5;

  /// Returns estimated delivery minutes from [distanceInKm].
  /// Returns null if [distanceInKm] is null.
  /// Optionally clamps result to [minMinutes]..[maxMinutes].
  static int? estimatedDeliveryMinutes(
    double? distanceInKm, {
    int minMinutes = 1,
    int? maxMinutes,
  }) {
    if (distanceInKm == null) return null;
    final raw = (distanceInKm * minutesPerKm).round();
    final max = maxMinutes ?? raw;
    // int.clamp requires lower <= upper; when raw is 0, max becomes 0 but
    // minMinutes is 1 → invalid. Ensure upper bound is never below [minMinutes].
    final upper = math.max(minMinutes, max);
    return raw.clamp(minMinutes, upper);
  }
}
