import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/presentation/state/store_list_filter_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'store_list_filter_provider.g.dart';

@riverpod
class StoreListFilterNotifier extends _$StoreListFilterNotifier {
  @override
  StoreListFilterState build() {
    return const StoreListFilterState();
  }

  void setOpenOnly(bool value) {
    state = state.copyWith(openOnly: value);
  }

  void toggleOpenOnly() {
    state = state.copyWith(openOnly: !state.openOnly);
  }

  void setPriceLevels(List<int> levels) {
    state = state.copyWith(priceLevels: List.from(levels));
  }

  void togglePriceLevel(int level) {
    final list = List<int>.from(state.priceLevels);
    if (list.contains(level)) {
      list.remove(level);
    } else {
      list.add(level);
      list.sort();
    }
    state = state.copyWith(priceLevels: list);
  }

  void setOrderType(StoreType? value) {
    state = state.copyWith(
      orderType: value,
      clearOrderType: value == null,
    );
  }

  void toggleOrderType() {
    final newValue =
        state.orderType == StoreType.pickupOnly ? null : StoreType.pickupOnly;
    state = state.copyWith(
      orderType: newValue,
      clearOrderType: newValue == null,
    );
  }

  void setStoreCategoryIds(List<int> ids) {
    state = state.copyWith(storeCategoryIds: List.from(ids));
  }

  void toggleStoreCategoryId(int id) {
    final ids = List<int>.from(state.storeCategoryIds);
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    state = state.copyWith(storeCategoryIds: ids);
  }

  void setSearch(String? value) {
    final trimmed = value?.trim();
    state = state.copyWith(
      search: trimmed?.isEmpty == true ? null : trimmed,
      clearSearch: trimmed == null || trimmed.isEmpty,
    );
  }

  void reset() {
    state = const StoreListFilterState();
  }
}
