import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';

/// App bar for rider order-finding page: today's earnings, accept credit, and stop-accepting button.
class RiderOrderFindingAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final double todayEarnings;
  final double acceptCredit;
  final VoidCallback onStopPressed;

  const RiderOrderFindingAppBarWidget({
    super.key,
    required this.todayEarnings,
    required this.acceptCredit,
    required this.onStopPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surfaceLight,
      automaticallyImplyLeading: false,
      actionsPadding: EdgeInsets.only(right: 16.w),
      title: Padding(
        padding: EdgeInsets.only(left: 16.w, top: 5.h, bottom: 10.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'รายได้วันนี้',
                      style: AppText.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      formatCurrency(
                        todayEarnings,
                        reverse: true,
                        showCurrencySymbol: false,
                      ),
                      style: AppText.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 17.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 1,
                  height: 35.h,
                  color: Colors.grey[400],
                  margin: EdgeInsets.symmetric(horizontal: 8.w),
                ),
                SizedBox(width: 8.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'เครดิตรับงาน',
                      style: AppText.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      formatCurrency(
                        acceptCredit,
                        reverse: true,
                        showCurrencySymbol: false,
                      ),
                      style: AppText.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 17.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            TextButton(
              onPressed: onStopPressed,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                child: Text(
                  'หยุดรับงาน',
                  style: AppText.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16.sp,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
