import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class GoogleLoginButtonWidget extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;

  const GoogleLoginButtonWidget({
    super.key,
    required this.isLoading,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 35.h,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.secondary,
          side: BorderSide(
            color: AppColors.secondary.withValues(alpha: 0.7),
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                height: 20.h,
                width: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.secondary.withValues(alpha: 0.3),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Google logo with real colors from SVG
                  SizedBox(
                    height: 20.h,
                    width: 20.w,
                    child: SvgPicture.asset(
                      'assets/icons/google_icon.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'ลงชื่อเข้าใช้ด้วยบัญชี Google',
                    style: AppText.button(AppColors.primaryTextLight),
                  ),
                ],
              ),
      ),
    );
  }
}
