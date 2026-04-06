import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/cart/data/datasources/cart_datasource.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_create_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_update_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';

/// Implementation of CartRepository
class CartRepositoryImpl implements CartRepository {
  final CartDatasource _remoteDataSource;

  CartRepositoryImpl({required CartDatasource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<List<Cart>>> listInCart() async {
    try {
      final response = await _remoteDataSource.listInCart();
      if (response.isSuccess && response.data != null) {
        // Convert list of CartResponse to list of Cart entities
        final carts = response.data!
            .map((cartResponse) => cartResponse.toEntity())
            .toList();

        return Result.success(carts);
      }

      // Return empty list if no carts
      return Result.success([]);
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
        Failure.unexpected(message: 'Failed to list carts: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> addItemToCart({
    required int menuId,
    required int quantity,
    required List<CartItemAttributeValue> attributeValues,
    String? additionalRequest,
    required TransportType orderType,
    required PaymentType? paymentType,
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
    String? note,
  }) async {
    try {
      final request = CartItemCreateRequest(
        menuId: menuId,
        quantity: quantity,
        attributeValues: attributeValues
            .map(
              (attr) => CartItemAttributeValueCreateRequest(
                attributeId: attr.attributeId,
                attributeValueId: attr.attributeValueId,
              ),
            )
            .toList(),
        additionalRequest: additionalRequest,
        orderType: orderType,
        paymentType: paymentType,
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
        note: note,
      );

      final response = await _remoteDataSource.addItemToCart(request: request);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to add item to cart',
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
          message: 'Failed to add item to cart: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<Cart>> getCartById({required int cartId}) async {
    try {
      final response = await _remoteDataSource.getCartById(cartId: cartId);
      if (response.isSuccess && response.data != null) {
        // Convert CartResponse to Cart entity
        return Result.success(response.data!.toEntity());
      }
      return Result.failure(
        Failure.server(message: response.errorMessage ?? 'Failed to get cart'),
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
        Failure.unexpected(message: 'Failed to get cart: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> updateCart({
    required int cartId,
    required CartUpdateRequest request,
  }) async {
    try {
      final response = await _remoteDataSource.updateCart(
        cartId: cartId,
        request: request,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update cart',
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
        Failure.unexpected(message: 'Failed to update cart: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> deleteCart({required int cartId}) async {
    try {
      final response = await _remoteDataSource.deleteCart(cartId: cartId);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete cart',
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
        Failure.unexpected(message: 'Failed to delete cart: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> updateCartItem({
    required int cartItemId,
    required CartItemUpdateRequest request,
  }) async {
    try {
      final response = await _remoteDataSource.updateCartItem(
        cartItemId: cartItemId,
        request: request,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update cart item',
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
          message: 'Failed to update cart item: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteCartItem({required int cartItemId}) async {
    try {
      final response = await _remoteDataSource.deleteCartItem(
        cartItemId: cartItemId,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete cart item',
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
          message: 'Failed to delete cart item: ${e.toString()}',
        ),
      );
    }
  }
}
