import 'package:freezed_annotation/freezed_annotation.dart';

part 'store_category.freezed.dart';

@freezed
class StoreCategory with _$StoreCategory {
  const factory StoreCategory({
    required int storeCategoryId,
    required String storeCategoryName,
    String? storeCategoryDescription,
  }) = _StoreCategory;

  const StoreCategory._();
}
