import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_item_update_request.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/types/payment_type.dart';

abstract class CartRepository {
  /// List all carts
  Future<Result<List<Cart>>> listInCart();

  /// Add item to cart
  Future<Result<void>> addItemToCart({
    required int menuId,
    required int quantity,
    required List<CartItemAttributeValue> attributeValues,
    String? additionalRequest,
    required TransportType orderType,
    required PaymentType? paymentType,
    // Address snapshot fields (required)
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
  });

  /// Get cart by ID
  Future<Result<Cart>> getCartById({required int cartId});

  /// Update cart
  Future<Result<void>> updateCart({
    required int cartId,
    required CartUpdateRequest request,
  });

  /// Delete cart
  Future<Result<void>> deleteCart({required int cartId});

  /// Update cart item
  Future<Result<void>> updateCartItem({
    required int cartItemId,
    required CartItemUpdateRequest request,
  });

  /// Delete cart item
  Future<Result<void>> deleteCartItem({required int cartItemId});
}

/// Helper class for cart item attribute value
class CartItemAttributeValue {
  final int attributeId;
  final int attributeValueId;
  final bool isActive;

  const CartItemAttributeValue({
    required this.attributeId,
    required this.attributeValueId,
    required this.isActive,
  });
}
