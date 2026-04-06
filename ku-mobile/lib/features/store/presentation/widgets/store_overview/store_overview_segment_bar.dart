import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Segment bar for store overview: ข้อมูลร้าน | รีวิวร้าน.
/// Same visual style as [OrderHistoryFilterWidget]; tap scrolls to section, scroll updates active segment.
class StoreOverviewSegmentBar extends StatelessWidget {
  const StoreOverviewSegmentBar({
    super.key,
    required this.selectedIndex,
    required this.onSegmentTap,
  });

  /// 0 = ข้อมูลร้าน, 1 = รีวิวร้าน
  final int selectedIndex;
  final ValueChanged<int> onSegmentTap;

  static const List<String> _labels = ['ข้อมูลร้าน', 'รีวิว'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 1.h),
      child: Row(
        children: List.generate(_labels.length, (index) {
          final isActive = selectedIndex == index;
          final color = isActive
              ? AppColors.primary
              : AppText.secondaryTextColor(context);
          return Expanded(
            child: GestureDetector(
              onTap: () => onSegmentTap(index),
              behavior: HitTestBehavior.translucent,
              child: Container(
                padding: EdgeInsets.fromLTRB(2.w, 0.h, 2.w, 8.h),
                decoration: isActive
                    ? BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: color, width: 2),
                        ),
                      )
                    : null,
                alignment: Alignment.center,
                child: Text(
                  _labels[index],
                  style: AppText.bodyLarge(context).copyWith(
                    fontSize: 18.sp,
                    color: color,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
