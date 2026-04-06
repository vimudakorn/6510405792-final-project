import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/menu/domain/entities/food_category.dart';

part 'food_category_response.freezed.dart';

@freezed
class FoodCategoryResponse with _$FoodCategoryResponse {
  const factory FoodCategoryResponse({
    required int foodCategoryId,
    required String foodCategoryName,
    String? foodCategoryDescription,
  }) = _FoodCategoryResponse;

  const FoodCategoryResponse._();

  factory FoodCategoryResponse.fromJson(Map<String, dynamic> json) {
    return FoodCategoryResponse(
      foodCategoryId: (json['food_category_id'] as num?)?.toInt() ?? 0,
      foodCategoryName:
          (json['food_category_name'] as String?) ?? '',
      foodCategoryDescription:
          json['food_category_description'] as String?,
    );
  }

  FoodCategory toEntity() {
    return FoodCategory(
      foodCategoryId: foodCategoryId,
      foodCategoryName: foodCategoryName,
      foodCategoryDescription: foodCategoryDescription,
    );
  }
}
