import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class CheckoutOrderItemsHeaderWidget extends StatelessWidget {
  final VoidCallback? onAddMoreItems;

  const CheckoutOrderItemsHeaderWidget({
    super.key,
    this.onAddMoreItems,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'รายการอาหารที่สั่ง',
          style: AppText.bodyLarge(context).copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onAddMoreItems,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'สั่งอาหารเพิ่ม',
                style: AppText.bodyMedium(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 20.sp,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

