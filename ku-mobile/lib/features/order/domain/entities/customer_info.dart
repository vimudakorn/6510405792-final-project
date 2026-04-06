import 'package:freezed_annotation/freezed_annotation.dart';

part 'customer_info.freezed.dart';

@freezed
class CustomerInfo with _$CustomerInfo {
  const factory CustomerInfo({
    required String customerId,
    required String customerFullName,
    required String customerPhoneNumber,
    String? shippingAddress,
    required String shippingAddressName,
    String? shippingAddressNote,
  }) = _CustomerInfo;
}
