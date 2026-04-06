import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';

/// Fixed bottom bar (same style as checkout): item count + "My cart" + total price
/// Tapping navigates to checkout for that cart.
class StoreMenuCartBottomBarWidget extends StatelessWidget {
  final Cart cart;

  const StoreMenuCartBottomBarWidget({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    final cartItems = cart.items;
    final totalQty = cartItems.fold(0, (sum, item) => sum + item.quantity);
    final foodTotal = cartItems.fold(0.0, (sum, item) {
      final attributeValuePrice = item.attributeValues.fold<double>(
        0.0,
        (attrSum, attr) =>
            attrSum + (attr.isActive ? attr.attributeValuePrice : 0.0),
      );
      return sum + ((item.menuPrice + attributeValuePrice) * item.quantity);
    });

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 1,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ElevatedButton(
          onPressed: () {
            context.push('/order/checkout/${cart.cartId}');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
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
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Center(
                      child: Text(
                        '$totalQty',
                        style: AppText.button(
                          AppColors.primary,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'ตะกร้าของฉัน',
                    style: AppText.button(
                      AppColors.white,
                    ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ],
              ),
              Text(
                formatCurrency(foodTotal),
                style: AppText.button(
                  AppColors.white,
                ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
