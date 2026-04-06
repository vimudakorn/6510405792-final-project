import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/store/domain/entities/store_category.dart';

part 'store_categories_response.freezed.dart';

@freezed
class StoreCategoriesResponse with _$StoreCategoriesResponse {
  const factory StoreCategoriesResponse({
    required int storeCategoryId,
    required String storeCategoryName,
    String? storeCategoryDesc,
  }) = _StoreCategoriesResponse;

  const StoreCategoriesResponse._();

  factory StoreCategoriesResponse.fromJson(Map<String, dynamic> json) {
    final id = json['store_category_id'];
    final name =
        json['category_name'] as String? ??
        json['store_category_name'] as String?;
    if (name == null) {
      throw FormatException(
        'StoreCategoriesResponse: missing category_name / store_category_name',
      );
    }
    return StoreCategoriesResponse(
      storeCategoryId: id is int ? id : (id as num).toInt(),
      storeCategoryName: name,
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
