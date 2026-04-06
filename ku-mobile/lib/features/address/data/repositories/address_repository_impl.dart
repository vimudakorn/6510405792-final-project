import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/address/data/datasources/address_datasource.dart';
import 'package:mobile_app/features/address/data/models/request/address_create_request.dart';
import 'package:mobile_app/features/address/data/models/request/address_update_request.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

/// Implementation of AddressRepository
class AddressRepositoryImpl implements AddressRepository {
  final AddressDatasource _remoteDataSource;

  AddressRepositoryImpl({required AddressDatasource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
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
  }) async {
    try {
      final request = AddressCreateRequest(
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

      final response = await _remoteDataSource.createAddress(request: request);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to create address',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to create address: ${e.toString()}',
        ),
      );
    }
  }

  @override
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
  }) async {
    try {
      final request = AddressUpdateRequest(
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

      final response = await _remoteDataSource.updateAddress(
        addressId: addressId,
        request: request,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update address',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update address: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<PagedResult<Address>>> findAddressPagination({
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    try {
      final response = await _remoteDataSource.findAddressPagination(
        offset: offset,
        size: size,
        search: search,
        sortBy: sortBy,
        sortType: sortType,
      );
      if (response.isSuccess && response.data != null) {
        // Convert list of AddressResponse to list of Address entities
        final addresses = response.data!
            .map((addressResponse) => addressResponse.toEntity())
            .toList();

        final pageSizeFromResponse = response.pageSize > 0
            ? response.pageSize
            : size;
        // Convert offset to page (page = offset / size + 1)
        final page = response.currentPage > 0
            ? response.currentPage
            : (offset / size).floor() + 1;

        return Result.success(
          PagedResult(
            items: addresses,
            pageSize: pageSizeFromResponse,
            page: page,
            hasNextPage: response.hasMorePages,
          ),
        );
      }

      // Return empty result if no addresses
      return Result.success(
        PagedResult(
          items: [],
          pageSize: size,
          page: (offset / size).floor() + 1,
          hasNextPage: false,
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to find addresses: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteAddress({required int addressId}) async {
    try {
      final response = await _remoteDataSource.deleteAddress(
        addressId: addressId,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete address',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to delete address: ${e.toString()}',
        ),
      );
    }
  }
}
