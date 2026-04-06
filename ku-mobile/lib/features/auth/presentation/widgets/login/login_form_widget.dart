import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/utils/validation_messages.dart';
import 'package:mobile_app/core/widget/form_icon_widget.dart';

class LoginFormWidget extends StatelessWidget {
  const LoginFormWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Email field
        FormIconWidget(
          formControlName: 'email',
          label: 'อีเมล',
          prefixIcon: const Icon(Iconsax.sms, color: Colors.grey),
          prefixIconSize: 20.sp,
          prefixIconPadding: EdgeInsets.symmetric(
            horizontal: 10.w,
            vertical: 10.h,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 15.w,
            vertical: 10.h,
          ),
          textStyle: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
          validationMessages: ValidationMessages.email(),
          showFloatingLabel: true,
        ),
        SizedBox(height: 20.h),

        // Password field
        FormIconWidget(
          formControlName: 'password',
          label: 'รหัสผ่าน',
          isPassword: true,
          prefixIcon: const Icon(Iconsax.lock_1, color: Colors.grey),
          prefixIconSize: 20.sp,
          prefixIconPadding: EdgeInsets.symmetric(
            horizontal: 10.w,
            vertical: 10.h,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 15.w,
            vertical: 11.h,
          ),
          textStyle: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
          validationMessages: ValidationMessages.password(),
          showFloatingLabel: true,
        ),
      ],
    );
  }
}
