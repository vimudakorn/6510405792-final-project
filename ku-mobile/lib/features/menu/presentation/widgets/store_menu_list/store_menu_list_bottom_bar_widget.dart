import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/menu/presentation/widgets/store_menu_list/store_menu_cart_bottom_bar_widget.dart';

/// Resolves cart for the given store and returns the bottom bar widget, or null if none.
/// Use in [Scaffold.bottomNavigationBar] so the page does not need to inline cart resolution.
class StoreMenuListBottomBarWidget {
  StoreMenuListBottomBarWidget._();

  /// Returns [StoreMenuCartBottomBarWidget] when this store has a cart, otherwise null.
  static Widget? buildOrNull(AsyncValue<List<Cart>> cartState, String storeId) {
    final currentStoreId = int.tryParse(storeId);
    if (currentStoreId == null || !cartState.hasValue) return null;
    final carts = cartState.value!
        .where((c) => c.storeId == currentStoreId)
        .toList();
    if (carts.isEmpty) return null;
    final cart = carts.first;
    return StoreMenuCartBottomBarWidget(cart: cart);
  }
}
