import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';

class CheckoutPickupLocationCardWidget extends StatelessWidget {
  final Cart cart;
  final VoidCallback onOpenDirections;

  const CheckoutPickupLocationCardWidget({
    super.key,
    required this.cart,
    required this.onOpenDirections,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ไปรับอาหารได้ที่',
          style: AppText.h6(
            context,
          ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
        ),
        SizedBox(height: 12.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Shop icon
            Icon(
              Iconsax.shop,
              size: 24.sp,
              color: AppText.primaryTextColor(context),
            ),
            SizedBox(width: 12.w),
            // Store name and store address
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    cart.storeName,
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.w900),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    cart.storeAddress,
                    style: AppText.bodyMedium(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.w),
            // Directions to store button
            ElevatedButton(
              onPressed: onOpenDirections,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: AppColors.primaryTextLight,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 0.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'เส้นทางไปร้าน',
                style: AppText.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryTextLight,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.borderLight,
        ),
      ],
    );
  }
}

