import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:mobile_app/features/cart/domain/usecases/delete_cart_usecase.dart';
import 'package:mobile_app/features/cart/domain/usecases/get_cart_items_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cart_controller.g.dart';

@riverpod
class CartController extends _$CartController {
  @override
  AsyncValue<List<Cart>> build() {
    return const AsyncValue.data([]);
  }

  Future<void> getCartItems() async {
    state = const AsyncValue.loading();

    try {
      final result = await GetCartItemsUseCase(sl<CartRepository>())();

      state = result.when(
        success: (data) => AsyncValue.data(data),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error getting cart items: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteCart({required int cartId}) async {
    // Optimistic update: remove cart from list immediately
    final currentCarts = state.value ?? [];
    final updatedCarts = currentCarts
        .where((cart) => cart.cartId != cartId)
        .toList();
    state = AsyncValue.data(updatedCarts);

    try {
      final result = await DeleteCartUseCase(sl<CartRepository>())(
        cartId: cartId,
      );

      result.when(
        success: (_) {
          // Cart already removed from list in optimistic update
        },
        error: (failure) {
          // Revert optimistic update on error
          state = AsyncValue.data(currentCarts);
          state = AsyncValue.error(failure.message, StackTrace.current);
        },
      );
    } catch (error, stackTrace) {
      // Revert optimistic update on error
      state = AsyncValue.data(currentCarts);
      debugPrint('Error deleting cart: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

@riverpod
class SwipedCartId extends _$SwipedCartId {
  @override
  int? build() {
    return null;
  }

  void setSwipedCartId(int? cartId) {
    state = cartId;
  }
}
