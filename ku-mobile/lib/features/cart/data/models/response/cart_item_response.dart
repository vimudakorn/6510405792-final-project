import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/cart/data/models/response/cart_item_attribute_value_response.dart';
import 'package:mobile_app/features/cart/domain/entities/cart_item.dart';
import 'package:mobile_app/features/cart/domain/entities/cart_item_attribute_value.dart';

part 'cart_item_response.freezed.dart';

@freezed
class CartItemResponse with _$CartItemResponse {
  const factory CartItemResponse({
    required int cartItemId,
    required int menuId,
    required String menuName,
    required double menuPrice,
    required int quantity,
    required List<CartItemAttributeValueResponse> cartItemAttributeValues,
    String? additionalRequest,
  }) = _CartItemResponse;

  const CartItemResponse._();

  factory CartItemResponse.fromJson(Map<String, dynamic> json) {
    return CartItemResponse(
      cartItemId: json['cart_item_id'] as int,
      menuId: json['menu_id'] as int,
      menuName: json['menu_name'] as String,
      menuPrice: (json['menu_price'] as num).toDouble(),
      quantity: json['quantity'] as int,
      cartItemAttributeValues:
          (json['cart_item_attribute_values'] as List<dynamic>?)
              ?.map(
                (item) => CartItemAttributeValueResponse.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      additionalRequest: json['addtional_request'] as String?,
    );
  }

  CartItem toEntity() {
    // Convert CartItemAttributeValueResponse to CartItemAttributeValue entity
    final attributeValues = cartItemAttributeValues
        .map(
          (attr) => CartItemAttributeValue(
            cartItemAttributeValueId: attr.cartItemAttributeValueId,
            attributeValueId: attr.attributeValueId,
            attributeValueTopic: attr.attributeValueTopic,
            attributeValuePrice: attr.attributeValuePrice,
            isActive: attr.isActive,
          ),
        )
        .toList();

    return CartItem(
      cartItemId: cartItemId,
      menuId: menuId,
      quantity: quantity,
      menuName: menuName,
      menuPrice: menuPrice,
      attributeValues: attributeValues,
      additionalRequest: additionalRequest,
    );
  }
}
