import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_create_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_update_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/data/models/response/cart_response.dart';

abstract class CartDatasource {
  /// List all carts
  Future<ResponseList<CartResponse>> listInCart();

  /// Add item to cart
  Future<ResponseVo<void>> addItemToCart({
    required CartItemCreateRequest request,
  });

  /// Get cart by ID
  Future<ResponseVo<CartResponse>> getCartById({required int cartId});

  /// Update cart
  Future<ResponseVo<void>> updateCart({
    required int cartId,
    required CartUpdateRequest request,
  });

  /// Delete cart
  Future<ResponseVo<void>> deleteCart({required int cartId});

  /// Update cart item
  Future<ResponseVo<void>> updateCartItem({
    required int cartItemId,
    required CartItemUpdateRequest request,
  });

  /// Delete cart item
  Future<ResponseVo<void>> deleteCartItem({required int cartItemId});
}
