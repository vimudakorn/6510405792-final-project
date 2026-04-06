import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute.dart';
import 'package:mobile_app/features/menu/domain/entities/food_category.dart';

part 'menu.freezed.dart';

@freezed
class Menu with _$Menu {
  const factory Menu({
    required int menuId,
    int? storeId,
    String? menuImagePath,
    required String menuTopic,
    FoodCategory? menuFoodCategory,
    required bool isSale,
    required String menuName,
    String? menuDescription,
    required double menuPrice,
    required double menuDiscount,
    required double menuSalePrice,
    int? menuStock,
    DateTime? menuStartDiscount,
    DateTime? menuEndDiscount,
    required int menuTotalOrderedQuantity,

    List<Attribute>? menuAttributes
  }) = _Menu;

  const Menu._();
}
