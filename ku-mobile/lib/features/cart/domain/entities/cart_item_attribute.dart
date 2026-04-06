import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item_attribute.freezed.dart';

@freezed
class CartItemAttribute with _$CartItemAttribute {
  const factory CartItemAttribute({
    required int cartItemAttributeId,
    required int cartItemId,
    required int attributeId,
  }) = _CartItemAttribute;
}
