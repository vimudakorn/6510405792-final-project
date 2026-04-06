import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';

class CartFloatingActionButtonWidget extends ConsumerStatefulWidget {
  const CartFloatingActionButtonWidget({super.key});

  @override
  ConsumerState<CartFloatingActionButtonWidget> createState() =>
      _CartFloatingActionButtonWidgetState();
}

class _CartFloatingActionButtonWidgetState
    extends ConsumerState<CartFloatingActionButtonWidget> {
  @override
  void initState() {
    super.initState();
    // Fetch cart items when widget is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartControllerProvider.notifier).getCartItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch cart state to get cart data
    final cartState = ref.watch(cartControllerProvider);

    // Calculate number of carts (number of stores)
    final int cartCount = cartState.maybeWhen(
      data: (carts) => carts.length,
      orElse: () => 0,
    );

    // Show only when there are carts
    if (cartCount == 0) {
      return const SizedBox.shrink();
    }

    return Positioned(
      right: 22.w,
      bottom: 16.h,
      child: FloatingActionButton(
        onPressed: () {
          context.push('/cart');
        },
        backgroundColor: AppColors.primary,
        elevation: 0,
        shape: const CircleBorder(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(
              Iconsax.shopping_cart_copy,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            // Badge showing cart count (overlapping with cart icon at top right)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                child: Center(
                  child: Text(
                    cartCount > 99 ? '99+' : cartCount.toString(),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
