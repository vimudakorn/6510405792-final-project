import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:mobile_app/features/cart/domain/usecases/get_cart_by_id_usecase.dart';
import 'package:mobile_app/features/cart/domain/usecases/update_cart_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cart_by_id_controller.g.dart';

@riverpod
class CartByIdController extends _$CartByIdController {
  @override
  AsyncValue<Cart?> build(int cartId) {
    // Auto-fetch when cartId is provided
    if (cartId > 0) {
      Future.microtask(() => getCartById(cartId: cartId));
    }
    return const AsyncValue.data(null);
  }

  Future<void> getCartById({
    required int cartId,
    bool showLoading = true,
  }) async {
    if (showLoading) {
      state = const AsyncValue.loading();
    }

    try {
      final result = await GetCartByIdUseCase(sl<CartRepository>())(
        cartId: cartId,
      );

      state = result.when(
        success: (cart) => AsyncValue.data(cart),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error getting cart by ID: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> updateCart({
    required int cartId,
    required CartUpdateRequest request,
    bool refreshAfterUpdate = true,
  }) async {
    try {
      final result = await UpdateCartUseCase(sl<CartRepository>())(
        cartId: cartId,
        request: request,
      );

      if (result.isFailure) {
        debugPrint('Error updating cart: ${result.failure.message}');
        return false;
      }

      if (refreshAfterUpdate) {
        getCartById(cartId: cartId);
      } else {
        final currentState = state;
        if (currentState.hasValue && currentState.value != null) {
          final currentCart = currentState.value!;
          final updatedCart = currentCart.copyWith(
            snapshotContactName:
                request.contactName ?? currentCart.snapshotContactName,
            snapshotContactPhoneNumber:
                request.contactPhoneNumber ??
                currentCart.snapshotContactPhoneNumber,
            snapshotAddressName:
                request.addressName ?? currentCart.snapshotAddressName,
            snapshotAddressLine1:
                request.addressLine1 ?? currentCart.snapshotAddressLine1,
            snapshotAddressLine2:
                request.addressLine2 ?? currentCart.snapshotAddressLine2,
            snapshotSubDistrict:
                request.subDistrict ?? currentCart.snapshotSubDistrict,
            snapshotDistrict: request.district ?? currentCart.snapshotDistrict,
            snapshotProvince:
                request.province ?? currentCart.snapshotProvince,
            snapshotZipCode: request.zipCode ?? currentCart.snapshotZipCode,
            snapshotLatitude: request.latitude ?? currentCart.snapshotLatitude,
            snapshotLongitude:
                request.longitude ?? currentCart.snapshotLongitude,
            snapshotNote: request.note ?? currentCart.snapshotNote,
            orderType: request.orderType ?? currentCart.orderType,
            paymentType: request.paymentType ?? currentCart.paymentType,
          );
          state = AsyncValue.data(updatedCart);
        }
        if (request.orderType != null) {
          await getCartById(cartId: cartId, showLoading: false);
        }
      }
      return true;
    } catch (error, _) {
      debugPrint('Error updating cart: $error');
      // Optionally show error to user
      return false;
    }
  }
}
