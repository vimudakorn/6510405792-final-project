import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/favourite/domain/entities/store_category.dart';


part 'store_category_response.freezed.dart';

@freezed
class StoreCategoryResponse with _$StoreCategoryResponse {
  const factory StoreCategoryResponse({
    required int storeCategoryId,
    required String storeCategoryName,
    String? storeCategoryDesc,
  }) = _StoreCategoryResponse;

  const StoreCategoryResponse._();

  factory StoreCategoryResponse.fromJson(Map<String, dynamic> json) {
    return StoreCategoryResponse(
      storeCategoryId: json['store_category_id'] as int,
      storeCategoryName: json['store_category_name'] as String,
      storeCategoryDesc: json['store_category_desc'] as String?,
    );
  }

  StoreCategory toEntity() {
    return StoreCategory(
      storeCategoryId: storeCategoryId,
      storeCategoryName: storeCategoryName,
      storeCategoryDescription: storeCategoryDesc,
    );
  }
}
