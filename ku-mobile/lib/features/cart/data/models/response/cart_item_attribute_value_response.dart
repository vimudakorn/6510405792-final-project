import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item_attribute_value_response.freezed.dart';

@freezed
class CartItemAttributeValueResponse with _$CartItemAttributeValueResponse {
  const factory CartItemAttributeValueResponse({
    required int cartItemAttributeValueId,
    required int attributeValueId,
    required String attributeValueTopic,
    required double attributeValuePrice,
    required bool isActive,
  }) = _CartItemAttributeValueResponse;

  const CartItemAttributeValueResponse._();

  factory CartItemAttributeValueResponse.fromJson(Map<String, dynamic> json) {
    return CartItemAttributeValueResponse(
      cartItemAttributeValueId: json['cart_item_attribute_value_id'] as int,
      attributeValueId: json['attribute_value_id'] as int,
      attributeValueTopic: json['attribute_value_topic'] as String,
      attributeValuePrice: (json['attribute_value_price'] as num).toDouble(),
      isActive: json['is_active'] as bool,
    );
  }
}
