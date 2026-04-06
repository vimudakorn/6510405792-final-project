import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

part 'address_response.freezed.dart';

@freezed
class AddressResponse with _$AddressResponse {
  const factory AddressResponse({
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
  }) = _AddressResponse;

  const AddressResponse._();

  factory AddressResponse.fromJson(Map<String, dynamic> json) {
    return AddressResponse(
      addressId: json['address_id'] as int,
      contactName: json['contact_name'] as String,
      contactPhoneNumber: json['contact_phone_number'] as String,
      addressName: json['address_name'] as String,
      addressLine1: json['address_line_1'] as String,
      addressLine2: json['address_line_2'] as String?,
      subDistrict: json['sub_district'] as String,
      district: json['district'] as String,
      province: json['province'] as String,
      zipCode: json['zip_code'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      label: AddressLabelType.fromString(json['label'] as String?),
      note: json['note'] as String?,
    );
  }

  Address toEntity() {
    return Address(
      addressId: addressId,
      contactName: contactName,
      contactPhoneNumber: contactPhoneNumber,
      addressName: addressName,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      subDistrict: subDistrict,
      district: district,
      province: province,
      zipCode: zipCode,
      latitude: latitude,
      longitude: longitude,
      label: label,
      note: note,
    );
  }
}
