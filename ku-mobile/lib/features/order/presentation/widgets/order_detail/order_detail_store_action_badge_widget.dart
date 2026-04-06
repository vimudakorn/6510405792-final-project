import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Badge for store action: icon + label, primary color, primary 0.1 background
class OrderDetailStoreActionBadgeWidget extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback? onTap;
  final bool useEnabledStyle;

  const OrderDetailStoreActionBadgeWidget({
    super.key,
    this.icon,
    required this.label,
    this.onTap,
    this.useEnabledStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = useEnabledStyle || onTap != null;
    final textColor = isEnabled
        ? AppColors.primary
        : AppColors.primary.withValues(alpha: 0.5);
    final backgroundColor = isEnabled
        ? AppColors.primary.withValues(alpha: 0.1)
        : AppColors.primary.withValues(alpha: 0.06);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18.sp, color: textColor),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: AppText.bodySmall(
                context,
              ).copyWith(color: textColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
