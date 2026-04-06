import 'package:dio/dio.dart';
import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/address/data/datasources/address_datasource.dart';
import 'package:mobile_app/features/address/data/models/request/address_create_request.dart';
import 'package:mobile_app/features/address/data/models/request/address_update_request.dart';
import 'package:mobile_app/features/address/data/models/response/address_response.dart';

/// Remote data source for address (API calls)
class AddressRemoteDatasource implements AddressDatasource {
  final DioClient _dioClient;

  AddressRemoteDatasource({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<ResponseVo<void>> createAddress({
    required AddressCreateRequest request,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.addressCreate,
        data: request.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(
        responseData,
        (json) {},
      );
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  @override
  Future<ResponseVo<void>> updateAddress({
    required int addressId,
    required AddressUpdateRequest request,
  }) async {
    try {
      final response = await _dioClient.put(
        ApiConstants.addressUpdate(addressId.toString()),
        data: request.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(
        responseData,
        (json) {},
      );
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  @override
  Future<ResponsePaging<AddressResponse>> findAddressPagination({
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'pagination_type': 'offset',
        'offset': offset,
        'size': size,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['q'] = search;
      }
      if (sortBy != null && sortBy.isNotEmpty) {
        queryParams['sort_by'] = sortBy;
      }
      if (sortType != null && sortType.isNotEmpty) {
        queryParams['sort_type'] = sortType;
      }

      final response = await _dioClient.get(
        ApiConstants.addressList,
        queryParameters: queryParams,
      );

      return ApiResponseFactory.createResponsePaging<AddressResponse>(
        response.data as Map<String, dynamic>,
        (json) => AddressResponse.fromJson(json),
      );
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  @override
  Future<ResponseVo<void>> deleteAddress({
    required int addressId,
  }) async {
    try {
      final response = await _dioClient.delete(
        ApiConstants.addressDelete(addressId.toString()),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(
        responseData,
        (json) {},
      );
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  void _handleDioException(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final message = e.response?.data?['message'] as String? ??
          e.message ??
          'Unknown error';

      if (statusCode == 401 || statusCode == 403) {
        throw AuthException(message: message);
      } else if (statusCode != null && statusCode >= 500) {
        throw ServerException(message: message, statusCode: statusCode);
      } else {
        throw ServerException(message: message, statusCode: statusCode ?? 400);
      }
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw NetworkException(message: 'Connection timeout');
    } else {
      throw NetworkException(message: e.message ?? 'Network error');
    }
  }
}

