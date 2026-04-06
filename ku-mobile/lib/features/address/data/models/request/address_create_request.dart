import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

part 'address_create_request.freezed.dart';

@freezed
class AddressCreateRequest with _$AddressCreateRequest {
  const factory AddressCreateRequest({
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
  }) = _AddressCreateRequest;

  const AddressCreateRequest._();

  Map<String, dynamic> toJson() {
    return {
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
      if (label != null) 'label': label!.value,
      if (note != null) 'note': note,
    };
  }
}
