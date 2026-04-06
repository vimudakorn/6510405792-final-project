import 'package:mobile_app/features/address/domain/entities/address.dart';

/// Model for storing current location address
/// Supports both saved Address and temporary location data
class CurrentLocationAddress {
  /// Saved Address if available (when selected from address list)
  final Address? savedAddress;
  
  /// Latitude coordinate
  final double latitude;
  
  /// Longitude coordinate
  final double longitude;
  
  /// Address name
  final String addressName;
  
  /// Address line 1
  final String addressLine1;
  
  /// Address line 2 (optional)
  final String? addressLine2;
  
  /// Sub district
  final String subDistrict;
  
  /// District
  final String district;
  
  /// Province
  final String province;
  
  /// Zip code
  final String zipCode;
  
  /// Contact name (from Profile)
  final String contactName;
  
  /// Contact phone number (from Profile)
  final String contactPhoneNumber;

  const CurrentLocationAddress({
    this.savedAddress,
    required this.latitude,
    required this.longitude,
    required this.addressName,
    required this.addressLine1,
    this.addressLine2,
    required this.subDistrict,
    required this.district,
    required this.province,
    required this.zipCode,
    required this.contactName,
    required this.contactPhoneNumber,
  });

  /// Create from saved Address
  factory CurrentLocationAddress.fromAddress(Address address) {
    return CurrentLocationAddress(
      savedAddress: address,
      latitude: address.latitude,
      longitude: address.longitude,
      addressName: address.addressName,
      addressLine1: address.addressLine1,
      addressLine2: address.addressLine2,
      subDistrict: address.subDistrict,
      district: address.district,
      province: address.province,
      zipCode: address.zipCode,
      contactName: address.contactName,
      contactPhoneNumber: address.contactPhoneNumber,
    );
  }
}

