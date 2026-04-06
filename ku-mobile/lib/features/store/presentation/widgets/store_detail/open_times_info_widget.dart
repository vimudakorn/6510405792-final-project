import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/extensions/string_extensions.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';

class OpenTimesInfoWidget extends StatelessWidget {
  final List<OpenTime> openTimes;

  const OpenTimesInfoWidget({super.key, required this.openTimes});

  @override
  Widget build(BuildContext context) {
    final dayNames = [
      'จันทร์',
      'อังคาร',
      'พุธ',
      'พฤหัสบดี',
      'ศุกร์',
      'เสาร์',
      'อาทิตย์',
    ];
    final sortedOpenTimes = List<OpenTime>.from(openTimes)
      ..sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'เวลาทำการ',
          style: AppText.bodySmall(
            context,
          ).copyWith(color: AppColors.secondaryTextLight),
        ),
        SizedBox(height: 4.h),
        ...sortedOpenTimes.map((openTime) {
          final dayName = dayNames[openTime.dayOfWeek - 1];
          final openTimeStr = openTime.openTime != null
              ? openTime.openTime!.toTimeString()
              : 'ปิด';
          final closeTimeStr = openTime.closeTime != null
              ? openTime.closeTime!.toTimeString()
              : 'ปิด';

          return Padding(
            padding: EdgeInsets.only(bottom: 2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(dayName, style: AppText.bodyMedium(context)),
                Text(
                  openTime.openTime != null && openTime.closeTime != null
                      ? '$openTimeStr - $closeTimeStr'
                      : 'ปิดทำการ',
                  style: AppText.bodyMedium(context).copyWith(
                    color:
                        openTime.openTime != null && openTime.closeTime != null
                        ? null
                        : AppColors.secondaryTextLight,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
