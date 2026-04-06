import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item_upsert_request.freezed.dart';

@freezed
class CartItemUpsertRequest with _$CartItemUpsertRequest {
  const factory CartItemUpsertRequest({
    int? cartItemId,
    required int menuId,
    required int quantity,
    required List<CartItemAttributeValueUpsert> attributeValues,
  }) = _CartItemUpsertRequest;

  const CartItemUpsertRequest._();

  Map<String, dynamic> toJson() {
    return {
      if (cartItemId != null) 'cart_item_id': cartItemId,
      'menu_id': menuId,
      'quantity': quantity,
      'attribute_values': attributeValues.map((e) => e.toJson()).toList(),
    };
  }
}

@freezed
class CartItemAttributeValueUpsert with _$CartItemAttributeValueUpsert {
  const factory CartItemAttributeValueUpsert({
    required int attributeValueId,
  }) = _CartItemAttributeValueUpsert;

  const CartItemAttributeValueUpsert._();

  Map<String, dynamic> toJson() {
    return {
      'attribute_value_id': attributeValueId,
    };
  }
}
