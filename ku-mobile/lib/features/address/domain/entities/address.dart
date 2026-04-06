import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

part 'address.freezed.dart';

@freezed
class Address with _$Address {
  const factory Address({
    required int addressId,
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
    AddressLabelType? label,
    String? note,
  }) = _Address;

  const Address._();
}
