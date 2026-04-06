import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/address/data/models/request/address_create_request.dart';
import 'package:mobile_app/features/address/data/models/request/address_update_request.dart';
import 'package:mobile_app/features/address/data/models/response/address_response.dart';

abstract class AddressDatasource {
  /// Create a new address
  Future<ResponseVo<void>> createAddress({
    required AddressCreateRequest request,
  });

  /// Update an existing address
  Future<ResponseVo<void>> updateAddress({
    required int addressId,
    required AddressUpdateRequest request,
  });

  /// Find addresses with pagination
  Future<ResponsePaging<AddressResponse>> findAddressPagination({
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  });

  /// Delete an address by ID
  Future<ResponseVo<void>> deleteAddress({
    required int addressId,
  });
}

