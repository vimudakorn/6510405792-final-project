import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/menu/data/models/response/food_category_response.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';

import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/core/utils/json_bool.dart';

part 'total_menu_response.freezed.dart';

@freezed
class TotalMenuResponse with _$TotalMenuResponse {
  const factory TotalMenuResponse({
    required int menuId,
    required String imagePath,
    required String topic,
    required FoodCategoryResponse foodCategory,
    required bool isSale,
    required String name,
    String? description,
    required double price,
    required double discount,
    required double salePrice,
    int? stock,
    DateTime? startDiscount,
    DateTime? endDiscount,
    required int totalOrderedQuantity,
  }) = _TotalMenuResponse;

  const TotalMenuResponse._();

  factory TotalMenuResponse.fromJson(Map<String, dynamic> json) {
    return TotalMenuResponse(
      menuId: (json['menu_id'] as num).toInt(),
      imagePath: (json['image_path'] as String?) ?? '',
      topic: (json['topic'] as String?) ?? '',
      foodCategory: FoodCategoryResponse.fromJson(
        json['food_category'] as Map<String, dynamic>? ?? {},
      ),
      isSale: parseJsonBool(json['is_sale'] ?? json['isSale']),
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      salePrice: (json['sale_price'] as num?)?.toDouble() ?? 0,
      stock: json['stock'] != null ? (json['stock'] as num).toInt() : null,
      startDiscount: json['start_discount'] != null
          ? DateTimeUtils.parseUtc(json['start_discount'])
          : null,
      endDiscount: json['end_discount'] != null
          ? DateTimeUtils.parseUtc(json['end_discount'])
          : null,
      totalOrderedQuantity:
          (json['total_ordered_quantity'] as num?)?.toInt() ?? 0,
    );
  }

  Menu toEntity() {
    return Menu(
      menuId: menuId,
      storeId: null,
      menuImagePath: imagePath.isEmpty ? null : imagePath,
      menuTopic: topic,
      menuFoodCategory: foodCategory.toEntity(),
      isSale: isSale,
      menuName: name,
      menuDescription: description,
      menuPrice: price,
      menuDiscount: discount,
      menuSalePrice: salePrice,
      menuStock: stock,
      menuStartDiscount: startDiscount,
      menuEndDiscount: endDiscount,
      menuTotalOrderedQuantity: totalOrderedQuantity,
      menuAttributes: null, // TotalMenuResponse has no attributes
    );
  }
}
