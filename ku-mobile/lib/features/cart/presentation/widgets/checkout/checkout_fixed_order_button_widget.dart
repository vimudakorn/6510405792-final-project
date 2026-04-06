import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/providers/cart_provider.dart';
import 'package:mobile_app/core/providers/profile_provider.dart';
import 'package:mobile_app/core/utils/customer_behavior_score_utils.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';

class CheckoutFixedOrderButtonWidget extends ConsumerWidget {
  final String cartId;
  final TransportType selectedTransportType;
  final VoidCallback? onPressed;

  const CheckoutFixedOrderButtonWidget({
    super.key,
    required this.cartId,
    required this.selectedTransportType,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartIdInt = int.tryParse(cartId);
    final cartState = cartIdInt != null && cartIdInt > 0
        ? ref.watch(cartByIdControllerProvider(cartIdInt))
        : const AsyncValue<Cart?>.data(null);
    final cart = cartState.value;

    if (cart == null) {
      return const SizedBox.shrink();
    }

    final profile = ref.watch(getProfileControllerProvider).valueOrNull;
    final behaviorOk = customerMeetsMinimumBehaviorScore(profile);

    final cartItems = cart.items;
    final totalQty = cartItems.fold(0, (sum, item) => sum + item.quantity);
    // Calculate food total: sum of (menuPrice + sum of active attribute prices) * quantity for each item
    final foodTotal = cartItems.fold(0.0, (sum, item) {
      final attributeValuePrice = item.attributeValues.fold<double>(
        0.0,
        (attrSum, attr) =>
            attrSum + (attr.isActive ? attr.attributeValuePrice : 0.0),
      );
      return sum + ((item.menuPrice + attributeValuePrice) * item.quantity);
    });
    final transportPrice = cart.transportPrice;
    final grandTotal =
        foodTotal +
        (selectedTransportType == TransportType.delivery ? transportPrice : 0);
    final isEnabled = cart.items.isNotEmpty && behaviorOk;

    final buttonText = selectedTransportType == TransportType.delivery
        ? 'สั่งเลย'
        : 'สั่งไว้รับเลย';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 1,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: Colors.grey[400],
            disabledForegroundColor: Colors.grey[200],
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 21.w,
                    height: 21.w,
                    decoration: BoxDecoration(
                      color: isEnabled ? AppColors.white : Colors.grey[200],
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Center(
                      child: Text(
                        '$totalQty',
                        style: AppText.button(
                          isEnabled ? AppColors.primary : Colors.grey[400]!,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    buttonText,
                    style: AppText.button(
                      isEnabled ? AppColors.white : Colors.grey[200]!,
                    ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ],
              ),
              Text(
                formatCurrency(grandTotal),
                style: AppText.button(
                  isEnabled ? AppColors.white : Colors.grey[200]!,
                ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
