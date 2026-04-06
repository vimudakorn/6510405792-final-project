import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class LoginHeaderWidget extends StatelessWidget {
  const LoginHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 30.h, bottom: 30.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(
              'ยินดีต้อนรับ',
              style: AppText.h3(context).copyWith(
                fontWeight: FontWeight.w900,
                shadows: <Shadow>[
                  Shadow(
                    offset: const Offset(3.0, 3.0),
                    blurRadius: 10.0,
                    color: Colors.black.withValues(alpha: 0.18),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 5.h),
          SizedBox(
            width: double.infinity,
            child: Text(
              'เข้าสู่ระบบบัญชีของคุณ',
              style: AppText.labelLarge(context).copyWith(
                color: const Color.fromARGB(255, 151, 151, 151),
                fontWeight: FontWeight.w900,
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
