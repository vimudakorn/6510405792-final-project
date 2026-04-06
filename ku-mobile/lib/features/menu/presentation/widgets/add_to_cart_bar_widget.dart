import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/presentation/controllers/attribute_selection_controller.dart';
import 'package:mobile_app/features/menu/presentation/utils/menu_attribute_price_utils.dart';

class AddToCartBar extends ConsumerWidget {
  final Menu menu;

  const AddToCartBar({super.key, required this.menu});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(attributeSelectionControllerProvider.notifier);
    final selectionState = ref.watch(attributeSelectionControllerProvider);
    final optionPrice = sumSelectedAttributePrices(
      menu,
      selectionState.selected,
    );
    final totalPrice = menu.menuPrice + optionPrice;

    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              offset: Offset(0, -4),
              color: Colors.black12,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Price row
            Row(
              children: [
                const Text('รวม'),
                const Spacer(),
                Text(
                  '${totalPrice.toStringAsFixed(0)} ฿',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 12.h),

            /// Add to cart button
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  final isValid = controller.validateRequired(
                    menu.menuAttributes!,
                  );

                  if (!isValid) {
                    _showRequiredSnackBar(context);
                    return;
                  }

                  _addToCart(context, ref, menu);
                },
                child: const Text(
                  'เพิ่มลงตะกร้า',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart(BuildContext context, WidgetRef ref, Menu menu) {
    final selection = ref.read(attributeSelectionControllerProvider).selected;

    /// TODO: map payload → cart
    debugPrint('ADD TO CART');
    debugPrint('menuId: ${menu.menuId}');
    debugPrint('options: $selection');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('เพิ่มลงตะกร้าแล้ว'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showRequiredSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('กรุณาเลือกตัวเลือกให้ครบ'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
