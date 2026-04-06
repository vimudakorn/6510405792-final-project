import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_text.dart';

/// Submit button for rider registration with loading state.
class RegisterRiderSubmitButtonWidget extends StatelessWidget {
  const RegisterRiderSubmitButtonWidget({
    super.key,
    required this.onPressed,
    required this.isSubmitting,
    this.label = 'สมัครไรเดอร์',
  });

  final VoidCallback? onPressed;
  final bool isSubmitting;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40.h,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          elevation: 0,
        ),
        child: isSubmitting
            ? SizedBox(
                height: 20.h,
                width: 20.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label, style: AppText.button()),
      ),
    );
  }
}
