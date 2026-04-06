import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

abstract class AddressRepository {
  /// Create a new address
  Future<Result<void>> createAddress({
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
  });

  /// Update an existing address
  Future<Result<void>> updateAddress({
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
  });

  /// Find addresses with pagination
  Future<Result<PagedResult<Address>>> findAddressPagination({
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  });

  /// Delete an address by ID
  Future<Result<void>> deleteAddress({required int addressId});
}
