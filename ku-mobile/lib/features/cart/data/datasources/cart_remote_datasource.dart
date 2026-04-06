import 'package:dio/dio.dart';
import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/cart/data/datasources/cart_datasource.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_create_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_update_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/data/models/response/cart_response.dart';

/// Remote data source for cart (API calls)
class CartRemoteDatasource implements CartDatasource {
  final DioClient _dioClient;

  CartRemoteDatasource({required DioClient dioClient}) : _dioClient = dioClient;

  @override
  Future<ResponseList<CartResponse>> listInCart() async {
    try {
      final response = await _dioClient.get(ApiConstants.cartList);

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseList<CartResponse>(
        responseData,
        (json) => CartResponse.fromJson(json),
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<void>> addItemToCart({
    required CartItemCreateRequest request,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.cartAddItem,
        data: request.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(responseData, (json) {});
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<CartResponse>> getCartById({required int cartId}) async {
    try {
      final response = await _dioClient.get(ApiConstants.cartGetById(cartId));

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<CartResponse>(
        responseData,
        (json) => CartResponse.fromJson(json),
      );
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<void>> updateCart({
    required int cartId,
    required CartUpdateRequest request,
  }) async {
    try {
      final response = await _dioClient.put(
        ApiConstants.cartUpdate(cartId),
        data: request.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(responseData, (json) {});
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<void>> deleteCart({required int cartId}) async {
    try {
      final response = await _dioClient.delete(ApiConstants.cartDelete(cartId));

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(responseData, (json) {});
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<void>> updateCartItem({
    required int cartItemId,
    required CartItemUpdateRequest request,
  }) async {
    try {
      final response = await _dioClient.put(
        ApiConstants.cartItemUpdate(cartItemId),
        data: request.toJson(),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(responseData, (json) {});
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  @override
  Future<ResponseVo<void>> deleteCartItem({required int cartItemId}) async {
    try {
      final response = await _dioClient.delete(
        ApiConstants.cartItemDelete(cartItemId),
      );

      final responseData = response.data as Map<String, dynamic>;
      return ApiResponseFactory.createResponseVo<void>(responseData, (json) {});
    } on DioException catch (e) {
      _handleDioException(e);
    }
  }

  /// Handle Dio exceptions and throw appropriate app exceptions
  Never _handleDioException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      throw NetworkException(
        message: 'Network error occurred',
        originalError: e,
      );
    }

    final statusCode = e.response?.statusCode;
    final message =
        _extractErrorMessage(e.response?.data) ??
        e.response?.statusMessage ??
        'Server error occurred';

    if (statusCode == 401) {
      throw AuthException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 403) {
      throw PermissionException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 404) {
      throw NotFoundException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 409) {
      throw ConflictException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode == 429) {
      throw RateLimitException(
        message: message,
        code: statusCode.toString(),
        originalError: e,
      );
    } else if (statusCode != null && statusCode >= 500) {
      throw ServerException(
        message: message,
        statusCode: statusCode,
        code: statusCode.toString(),
        originalError: e,
      );
    } else {
      throw ServerException(
        message: message,
        statusCode: statusCode,
        originalError: e,
      );
    }
  }

  /// Extract error message from response data
  String? _extractErrorMessage(dynamic responseData) {
    if (responseData == null) return null;
    if (responseData is! Map<String, dynamic>) return null;

    try {
      // Try to get message from header
      final header = responseData['header'];
      if (header is Map<String, dynamic>) {
        return header['message'] as String?;
      }

      // Try to get message directly
      return responseData['message'] as String?;
    } catch (e) {
      return null;
    }
  }
}
