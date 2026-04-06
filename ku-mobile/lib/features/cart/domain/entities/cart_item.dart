import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/cart/domain/entities/cart_item_attribute_value.dart';

part 'cart_item.freezed.dart';

@freezed
class CartItem with _$CartItem {
  const factory CartItem({
    required int cartItemId,
    required int menuId,
    required int quantity,
    required String menuName,
    required double menuPrice,
    required List<CartItemAttributeValue> attributeValues,
    String? additionalRequest,
  }) = _CartItem;

  const CartItem._();
}
