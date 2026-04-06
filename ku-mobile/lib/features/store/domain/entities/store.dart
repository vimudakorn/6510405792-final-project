import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/entities/store_category.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';

part 'store.freezed.dart';

@freezed
class Store with _$Store {
  const factory Store({
    required int storeId,
    required String storeName,
    String? storeDescription,
    required String storeAddress,
    String? storeImage,
    required String storeLatitude,
    required String storeLongitude,
    required double rating,
    required int reviewsCount,
    // Per-star review counts (only for customer-submitted reviews)
    @Default(0) int star1Count,
    @Default(0) int star2Count,
    @Default(0) int star3Count,
    @Default(0) int star4Count,
    @Default(0) int star5Count,

    /// Distance in km from user's location (when provided in API)
    double? distanceInKm,

    /// Delivery price in THB when distance is provided
    double? deliveryPriceInThb,
    required List<OpenTime> openTimes,
    required List<StoreCategory> storeCategories,
    required StoreType storeType,
    required StoreStatus storeStatus,
    int? behaviorScore,
    bool? isVerify,
  }) = _Store;

  const Store._();

  /// Open / close / soon from today's row in [openTimes] (device local time).
  /// Does not use [storeStatus] from the API.
  StoreStatus statusFromOpenTimes([DateTime? clock]) {
    final now = (clock ?? DateTime.now()).toLocal();
    final today = openTimes.firstWhere(
      (ot) => ot.dayOfWeek == now.weekday,
      orElse: () => OpenTime(dayOfWeek: now.weekday),
    );
    final openMin = _minutesOfDayFromOpenTimeString(today.openTime);
    final closeMin = _minutesOfDayFromOpenTimeString(today.closeTime);
    if (openMin == null || closeMin == null) {
      return StoreStatus.close;
    }
    if (openMin == closeMin) {
      return StoreStatus.close;
    }
    final nowMin = now.hour * 60 + now.minute;
    return _storeStatusFromDayMinutes(
      nowMin: nowMin,
      openMin: openMin,
      closeMin: closeMin,
    );
  }
}

int? _minutesOfDayFromOpenTimeString(String? iso) {
  if (iso == null) return null;
  final dt = DateTimeUtils.parseUtc(iso);
  return dt.hour * 60 + dt.minute;
}

StoreStatus _storeStatusFromDayMinutes({
  required int nowMin,
  required int openMin,
  required int closeMin,
}) {
  if (openMin < closeMin) {
    if (nowMin < openMin) return StoreStatus.soon;
    if (nowMin <= closeMin) return StoreStatus.open;
    return StoreStatus.close;
  }
  final inOvernightWindow = nowMin >= openMin || nowMin <= closeMin;
  if (inOvernightWindow) return StoreStatus.open;
  if (nowMin > closeMin && nowMin < openMin) return StoreStatus.soon;
  return StoreStatus.close;
}
