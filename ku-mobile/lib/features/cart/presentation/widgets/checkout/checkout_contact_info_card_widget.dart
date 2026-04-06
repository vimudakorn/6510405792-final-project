import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';

class CheckoutContactInfoCardWidget extends StatelessWidget {
  final Cart cart;
  final VoidCallback onTap;

  const CheckoutContactInfoCardWidget({
    super.key,
    required this.cart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Always use cart from API as source of truth
    final contactName = cart.snapshotContactName;
    final contactPhone = cart.snapshotContactPhoneNumber;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Row(
        children: [
          // User icon
          Icon(
            Iconsax.user_copy,
            size: 24.sp,
            color: AppText.primaryTextColor(context),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contactName,
                  style: AppText.bodyMedium(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                Text(contactPhone, style: AppText.bodyMedium(context)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppText.primaryTextColor(context)),
        ],
      ),
    );
  }
}

