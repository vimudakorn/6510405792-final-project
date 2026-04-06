import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/domain/entities/customer_info.dart';

part 'customer_info_response.freezed.dart';

@freezed
class CustomerInfoResponse with _$CustomerInfoResponse {
  const factory CustomerInfoResponse({
    required String customerId,
    required String customerFullName,
    required String customerPhoneNumber,
    String? shippingAddress,
    required String shippingAddressName,
    String? shippingAddressNote,
  }) = _CustomerInfoResponse;

  const CustomerInfoResponse._();

  factory CustomerInfoResponse.fromJson(Map<String, dynamic> json) {
    return CustomerInfoResponse(
      customerId: json['customer_id'] as String,
      customerFullName: json['customer_fullname'] as String,
      customerPhoneNumber: json['customer_phone_number'] as String,
      shippingAddress: json['shipping_address'] as String?,
      shippingAddressName: json['shipping_address_name'] as String? ?? '',
      shippingAddressNote: json['shipping_address_note'] as String?,
    );
  }

  CustomerInfo toEntity() {
    return CustomerInfo(
      customerId: customerId,
      customerFullName: customerFullName,
      customerPhoneNumber: customerPhoneNumber,
      shippingAddress: shippingAddress,
      shippingAddressName: shippingAddressName,
      shippingAddressNote: shippingAddressNote,
    );
  }
}
