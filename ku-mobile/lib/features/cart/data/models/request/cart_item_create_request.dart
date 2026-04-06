import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';

part 'cart_item_create_request.freezed.dart';

@freezed
class CartItemCreateRequest with _$CartItemCreateRequest {
  const factory CartItemCreateRequest({
    required int menuId,
    required int quantity,
    required List<CartItemAttributeValueCreateRequest> attributeValues,
    String? additionalRequest,
    required TransportType orderType,
    required PaymentType? paymentType,
    // Address snapshot fields (required)
    required String contactName,
    required String contactPhoneNumber,
    required String addressName,
    required String addressLine1,
    String? addressLine2,
    required String subDistrict,
    required String district,
    required String province,
    required String zipCode,
    required double latitude,
    required double longitude,
    String? note,
  }) = _CartItemCreateRequest;

  const CartItemCreateRequest._();

  Map<String, dynamic> toJson() {
    return {
      'menu_id': menuId,
      'quantity': quantity,
      'attribute_values': attributeValues.map((e) => e.toJson()).toList(),
      if (additionalRequest != null) 'additional_request': additionalRequest,
      'order_type': orderType.value,
      if (paymentType != null) 'payment_type': paymentType!.value,
      'contact_name': contactName,
      'contact_phone_number': contactPhoneNumber,
      'address_name': addressName,
      'address_line_1': addressLine1,
      if (addressLine2 != null) 'address_line_2': addressLine2,
      'sub_district': subDistrict,
      'district': district,
      'province': province,
      'zip_code': zipCode,
      'latitude': latitude,
      'longitude': longitude,
      if (note != null) 'note': note,
    };
  }
}

@freezed
class CartItemAttributeValueCreateRequest
    with _$CartItemAttributeValueCreateRequest {
  const factory CartItemAttributeValueCreateRequest({
    required int attributeId,
    required int attributeValueId,
  }) = _CartItemAttributeValueCreateRequest;

  const CartItemAttributeValueCreateRequest._();

  Map<String, dynamic> toJson() {
    return {
      'attribute_id': attributeId,
      'attribute_value_id': attributeValueId,
    };
  }
}
