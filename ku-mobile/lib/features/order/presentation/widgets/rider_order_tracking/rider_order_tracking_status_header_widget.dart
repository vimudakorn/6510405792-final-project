import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Header row: icon + status label. Used by all rider tracking status content widgets.
class RiderOrderTrackingStatusHeaderWidget extends StatelessWidget {
  final String label;

  const RiderOrderTrackingStatusHeaderWidget({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Iconsax.record_circle,
          size: 20.sp,
          color: AppColors.primary,
        ),
        SizedBox(width: 3.w),
        Text(
          label,
          style: AppText.bodyMedium(context).copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            fontSize: 16.sp,
          ),
        ),
      ],
    );
  }
}
