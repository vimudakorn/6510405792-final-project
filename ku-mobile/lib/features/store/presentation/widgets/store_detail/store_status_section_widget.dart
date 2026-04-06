import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';

class StoreStatusSectionWidget extends StatelessWidget {
  final Store store;

  const StoreStatusSectionWidget({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    IconData icon;

    switch (store.statusFromOpenTimes()) {
      case StoreStatus.open:
        label = 'กำลังเปิดร้าน';
        color = AppColors.success;
        icon = Icons.check_circle;
        break;
      case StoreStatus.close:
        label = 'ปิดร้าน';
        color = AppColors.error;
        icon = Icons.cancel;
        break;
      case StoreStatus.soon:
        label = 'เปิดเร็วๆ นี้';
        color = AppColors.warning;
        icon = Icons.schedule;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      color: Colors.transparent,
      child: Row(
        children: [
          Icon(icon, size: 24.sp, color: color),
          SizedBox(width: 12.w),
          Text(
            label,
            style: AppText.h6(
              context,
            ).copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
