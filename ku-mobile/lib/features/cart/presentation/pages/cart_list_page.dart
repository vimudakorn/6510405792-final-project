import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/cart/presentation/controllers/cart_controller.dart';
import 'package:mobile_app/features/cart/presentation/widgets/cart_list/cart_list_widget.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    // Fetch cart items when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartControllerProvider.notifier).getCartItems();
    });
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartControllerProvider);
    final cartCount = cartState.maybeWhen(
      data: (carts) => carts.length,
      orElse: () => 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ตะกร้าทั้งหมด ($cartCount)',
          style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
        ),
        titleSpacing: 0,
        actions: [
          TextButton(
            onPressed: _toggleEditMode,
            child: Text(
              _isEditMode ? 'เสร็จสิ้น' : 'แก้ไข',
              style: AppText.bodyMedium(
                context,
              ).copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [CartListWidget(isEditMode: _isEditMode)],
      ),
    );
  }
}
