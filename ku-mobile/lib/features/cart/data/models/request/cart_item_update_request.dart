import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_upsert_request.dart';

part 'cart_item_update_request.freezed.dart';

@freezed
class CartItemUpdateRequest with _$CartItemUpdateRequest {
  const factory CartItemUpdateRequest({
    required int quantity,
    required List<CartItemAttributeValueUpsert> attributeValues,
    String? additionalRequest,
  }) = _CartItemUpdateRequest;

  const CartItemUpdateRequest._();

  Map<String, dynamic> toJson() {
    return {
      'quantity': quantity,
      'attribute_values': attributeValues.map((e) => e.toJson()).toList(),
      if (additionalRequest != null) 'additional_request': additionalRequest,
    };
  }
}
