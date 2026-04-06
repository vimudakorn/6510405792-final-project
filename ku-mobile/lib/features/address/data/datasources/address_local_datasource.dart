import 'dart:convert';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/app_storage.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/current_location_address.dart';
import '../../domain/types/address_label_type.dart';

/// Local data source for address (storage operations)
abstract class AddressLocalDataSource {
  /// Get stored current location address
  Future<CurrentLocationAddress?> getCurrentLocationAddress();

  /// Save current location address to storage
  Future<void> saveCurrentLocationAddress(CurrentLocationAddress address);

  /// Clear current location address data
  Future<void> clearCurrentLocationAddress();

  /// Check if current location address exists
  Future<bool> hasCurrentLocationAddress();
}

/// Implementation of AddressLocalDataSource using AppStorage
class AddressLocalDataSourceImpl implements AddressLocalDataSource {
  final AppStorage _appStorage;
  static const String _currentLocationAddressKey = 'current_location_address';

  AddressLocalDataSourceImpl(this._appStorage);

  @override
  Future<CurrentLocationAddress?> getCurrentLocationAddress() async {
    try {
      final addressJson = await _appStorage.getString(_currentLocationAddressKey);

      // No address stored
      if (addressJson == null || addressJson.isEmpty) {
        return null;
      }

      // Parse JSON to CurrentLocationAddress
      final Map<String, dynamic> json = jsonDecode(addressJson);
      return _fromJson(json);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get current location address from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> saveCurrentLocationAddress(
    CurrentLocationAddress address,
  ) async {
    try {
      // Convert CurrentLocationAddress to JSON
      final json = _toJson(address);
      final addressJson = jsonEncode(json);

      await _appStorage.saveString(_currentLocationAddressKey, addressJson);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save current location address to storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> clearCurrentLocationAddress() async {
    try {
      await _appStorage.remove(_currentLocationAddressKey);
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear current location address from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<bool> hasCurrentLocationAddress() async {
    try {
      final address = await _appStorage.getString(_currentLocationAddressKey);
      return address != null && address.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Convert CurrentLocationAddress to JSON
  Map<String, dynamic> _toJson(CurrentLocationAddress address) {
    return {
      'savedAddress': address.savedAddress != null
          ? {
              'addressId': address.savedAddress!.addressId,
              'contactName': address.savedAddress!.contactName,
              'contactPhoneNumber': address.savedAddress!.contactPhoneNumber,
              'addressName': address.savedAddress!.addressName,
              'addressLine1': address.savedAddress!.addressLine1,
              'addressLine2': address.savedAddress!.addressLine2,
              'subDistrict': address.savedAddress!.subDistrict,
              'district': address.savedAddress!.district,
              'province': address.savedAddress!.province,
              'zipCode': address.savedAddress!.zipCode,
              'latitude': address.savedAddress!.latitude,
              'longitude': address.savedAddress!.longitude,
              'label': address.savedAddress!.label?.value,
              'note': address.savedAddress!.note,
            }
          : null,
      'latitude': address.latitude,
      'longitude': address.longitude,
      'addressName': address.addressName,
      'addressLine1': address.addressLine1,
      'addressLine2': address.addressLine2,
      'subDistrict': address.subDistrict,
      'district': address.district,
      'province': address.province,
      'zipCode': address.zipCode,
      'contactName': address.contactName,
      'contactPhoneNumber': address.contactPhoneNumber,
    };
  }

  /// Convert JSON to CurrentLocationAddress
  CurrentLocationAddress _fromJson(Map<String, dynamic> json) {
    Address? savedAddress;
    if (json['savedAddress'] != null) {
      final savedJson = json['savedAddress'] as Map<String, dynamic>;
      savedAddress = Address(
        addressId: savedJson['addressId'] as int,
        contactName: savedJson['contactName'] as String,
        contactPhoneNumber: savedJson['contactPhoneNumber'] as String,
        addressName: savedJson['addressName'] as String,
        addressLine1: savedJson['addressLine1'] as String,
        addressLine2: savedJson['addressLine2'] as String?,
        subDistrict: savedJson['subDistrict'] as String,
        district: savedJson['district'] as String,
        province: savedJson['province'] as String,
        zipCode: savedJson['zipCode'] as String,
        latitude: (savedJson['latitude'] as num).toDouble(),
        longitude: (savedJson['longitude'] as num).toDouble(),
        label: AddressLabelType.fromString(savedJson['label'] as String?),
        note: savedJson['note'] as String?,
      );
    }

    return CurrentLocationAddress(
      savedAddress: savedAddress,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      addressName: json['addressName'] as String,
      addressLine1: json['addressLine1'] as String,
      addressLine2: json['addressLine2'] as String?,
      subDistrict: json['subDistrict'] as String,
      district: json['district'] as String,
      province: json['province'] as String,
      zipCode: json['zipCode'] as String,
      contactName: json['contactName'] as String,
      contactPhoneNumber: json['contactPhoneNumber'] as String,
    );
  }
}

