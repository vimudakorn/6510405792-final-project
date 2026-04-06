import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/menu/data/models/response/attribute_response.dart';
import 'package:mobile_app/features/menu/data/models/response/food_category_response.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';

import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/core/utils/json_bool.dart';
import 'package:mobile_app/core/utils/json_bool.dart';

part 'menu_detail_response.freezed.dart';

@freezed
class MenuDetailResponse with _$MenuDetailResponse {
  const factory MenuDetailResponse({
    required int menuId,
    int? storeId,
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
    required List<AttributeResponse> attributes,
  }) = _MenuDetailResponse;

  const MenuDetailResponse._();

  factory MenuDetailResponse.fromJson(Map<String, dynamic> json) {
    return MenuDetailResponse(
      menuId: json['menu_id'] as int,
      storeId: (json['store_id'] as num?)?.toInt(),
      imagePath: json['image_path'] as String? ?? '',
      topic: json['topic'] as String,
      foodCategory: FoodCategoryResponse.fromJson(
        json['food_category'] as Map<String, dynamic>,
      ),
      isSale: parseJsonBool(json['is_sale'] ?? json['isSale']),
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      salePrice: (json['sale_price'] as num).toDouble(),
      stock: json['stock'] as int?,
      startDiscount: json['start_discount'] != null
          ? DateTimeUtils.parseUtc(json['start_discount'])
          : null,
      endDiscount: json['end_discount'] != null
          ? DateTimeUtils.parseUtc(json['end_discount'])
          : null,
      totalOrderedQuantity: json['total_ordered_quantity'] as int,
      attributes:
          (json['attributes'] as List<dynamic>?)
              ?.map(
                (item) =>
                    AttributeResponse.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Menu toEntity() {
    return Menu(
      menuId: menuId,
      storeId: storeId,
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
      menuAttributes: attributes.map((e) => e.toEntity()).toList(),
    );
  }
}
