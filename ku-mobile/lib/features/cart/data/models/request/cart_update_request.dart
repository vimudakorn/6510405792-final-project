import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';

part 'cart_update_request.freezed.dart';

@freezed
class CartUpdateRequest with _$CartUpdateRequest {
  const factory CartUpdateRequest({
    TransportType? orderType,
    PaymentType? paymentType,
    String? contactName,
    String? contactPhoneNumber,
    String? addressName,
    String? addressLine1,
    String? addressLine2,
    String? subDistrict,
    String? district,
    String? province,
    String? zipCode,
    double? latitude,
    double? longitude,
    String? note,
  }) = _CartUpdateRequest;

  const CartUpdateRequest._();

  Map<String, dynamic> toJson() {
    return {
      if (orderType != null) 'order_type': orderType!.value,
      if (paymentType != null) 'payment_type': paymentType!.value,
      if (contactName != null) 'contact_name': contactName,
      if (contactPhoneNumber != null)
        'contact_phone_number': contactPhoneNumber,
      if (addressName != null) 'address_name': addressName,
      if (addressLine1 != null) 'address_line_1': addressLine1,
      if (addressLine2 != null) 'address_line_2': addressLine2,
      if (subDistrict != null) 'sub_district': subDistrict,
      if (district != null) 'district': district,
      if (province != null) 'province': province,
      if (zipCode != null) 'zip_code': zipCode,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (note != null) 'note': note,
    };
  }
}
