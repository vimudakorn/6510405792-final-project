import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item_attribute_value.freezed.dart';

@freezed
class CartItemAttributeValue with _$CartItemAttributeValue {
  const factory CartItemAttributeValue({
    required int cartItemAttributeValueId,
    required int attributeValueId,
    required String attributeValueTopic,
    required double attributeValuePrice,
    required bool isActive,
  }) = _CartItemAttributeValue;

  const CartItemAttributeValue._();
}

