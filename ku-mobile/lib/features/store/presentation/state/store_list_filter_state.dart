import 'package:mobile_app/core/types/store_type.dart';

/// Price level ranges for API (1 = 0-50 THB, 2 = 51-100 THB, ... 5 = 201+ THB).
const List<({int minPrice, int maxPrice})> kPriceLevelRanges = [
  (minPrice: 0, maxPrice: 50),
  (minPrice: 51, maxPrice: 100),
  (minPrice: 101, maxPrice: 150),
  (minPrice: 151, maxPrice: 200),
  (minPrice: 201, maxPrice: 9999),
];

/// Filter state for the store list. Sent to API via `q` param.
class StoreListFilterState {
  const StoreListFilterState({
    this.openOnly = false,
    this.priceLevels = const [],
    this.orderType,
    this.storeCategoryIds = const [],
    this.search,
  });

  final bool openOnly;

  /// Selected price levels 1-5 (THB ranges). Mapped to min_price/max_price in buildStoreListQuery.
  final List<int> priceLevels;
  final StoreType? orderType;
  final List<int> storeCategoryIds;

  /// Search text for store name; when set, added to q as `store_name~` plus the term.
  final String? search;

  StoreListFilterState copyWith({
    bool? openOnly,
    List<int>? priceLevels,
    StoreType? orderType,
    bool clearOrderType = false,
    List<int>? storeCategoryIds,
    String? search,
    bool clearSearch = false,
  }) {
    return StoreListFilterState(
      openOnly: openOnly ?? this.openOnly,
      priceLevels: priceLevels ?? this.priceLevels,
      orderType: clearOrderType ? null : (orderType ?? this.orderType),
      storeCategoryIds: storeCategoryIds ?? this.storeCategoryIds,
      search: clearSearch ? null : (search ?? this.search),
    );
  }

  /// Reset to defaults.
  StoreListFilterState reset() => const StoreListFilterState();

  bool get hasActiveFilters =>
      openOnly ||
      priceLevels.isNotEmpty ||
      orderType != null ||
      storeCategoryIds.isNotEmpty ||
      (search != null && search!.trim().isNotEmpty);
}

/// Builds the `q` query string for the store list API from filter state.
/// Format: is_open=true,min_price=0,max_price=200,store_type=delivery-only,store_category_id=1|2
///
/// When [isPickupHomeMode] is true (home "สั่งไว้รับเลย" tab), [store_type] is forced to
/// `both|pick-up-only` regardless of [StoreListFilterState.orderType].
String buildStoreListQuery(
  StoreListFilterState state, {
  bool isPickupHomeMode = false,
}) {
  final parts = <String>[];
  if (state.openOnly) {
    parts.add('is_open=true');
  }
  if (state.priceLevels.isNotEmpty) {
    int minP = kPriceLevelRanges[0].minPrice;
    int maxP = kPriceLevelRanges[0].maxPrice;
    for (final level in state.priceLevels) {
      if (level >= 1 && level <= kPriceLevelRanges.length) {
        final r = kPriceLevelRanges[level - 1];
        if (r.minPrice < minP) minP = r.minPrice;
        if (r.maxPrice > maxP) maxP = r.maxPrice;
      }
    }
    parts.add('min_price=$minP');
    parts.add('max_price=$maxP');
  }
  if (isPickupHomeMode) {
    parts.add('store_type=${StoreType.pickupOnly.value}');
  } else {
    // Order for pickup chip: false → delivery-only, true → both
    parts.add(
      'store_type=${state.orderType == StoreType.pickupOnly ? StoreType.both.value : StoreType.deliveryOnly.value}',
    );
  }
  if (state.storeCategoryIds.isNotEmpty) {
    parts.add('store_category_id=${state.storeCategoryIds.join('|')}');
  }
  final searchTrimmed = state.search?.trim();
  if (searchTrimmed != null && searchTrimmed.isNotEmpty) {
    parts.add('store_name~$searchTrimmed');
  }
  return parts.join(',');
}
