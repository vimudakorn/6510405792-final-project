import 'package:freezed_annotation/freezed_annotation.dart';

part 'food_category.freezed.dart';

@freezed
class FoodCategory with _$FoodCategory {
  const factory FoodCategory({
    required int foodCategoryId,
    required String foodCategoryName,
    String? foodCategoryDescription,
     
  }) = _FoodCategory;

  const FoodCategory._();
}
