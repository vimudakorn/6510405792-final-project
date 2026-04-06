import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text.dart';

/// Single student card upload tile (front or back). Receives image path,
/// label, onTap, and isSubmitting from parent.
class StudentCardUploadWidget extends StatelessWidget {
  const StudentCardUploadWidget({
    super.key,
    this.imagePath,
    required this.label,
    required this.onTap,
    required this.isSubmitting,
  });

  final String? imagePath;
  final String label;
  final VoidCallback onTap;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardWidth = MediaQuery.sizeOf(context).width - 48.w;
    final cardHeight = cardWidth * (3 / 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppText.bodySmall(context).copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.secondaryTextLight,
          ),
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: isSubmitting ? null : onTap,
          child: Container(
            width: cardWidth,
            height: cardHeight,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceDark
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: (isDark
                          ? AppColors.borderDark
                          : AppColors.borderLight)
                      .withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9.r),
              child: imagePath != null
                  ? Image.file(
                      File(imagePath!),
                      fit: BoxFit.cover,
                      width: cardWidth,
                      height: cardHeight,
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt,
                            size: 48.sp,
                            color: AppColors.secondaryTextLight,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'แตะเพื่อถ่ายรูป',
                            style: AppText.bodySmall(context).copyWith(
                              color: AppColors.secondaryTextLight,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'เปิดกล้องเท่านั้น',
                            style: AppText.bodySmall(context).copyWith(
                              color: AppColors.secondaryTextLight,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
