import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// Filter category for order history
enum OrderHistoryFilter {
  inProgress('กำลังดำเนินการ'),
  completed('เสร็จสิ้น'),
  cancelled('ยกเลิก/ล้มเหลว');

  const OrderHistoryFilter(this.label);
  final String label;
}

class OrderHistoryFilterWidget extends StatelessWidget {
  const OrderHistoryFilterWidget({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final OrderHistoryFilter selectedFilter;
  final ValueChanged<OrderHistoryFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: OrderHistoryFilter.values.map((filter) {
          final isActive = selectedFilter == filter;
          final color = isActive
              ? AppColors.primary
              : AppText.secondaryTextColor(context);
          return GestureDetector(
            onTap: () => onFilterChanged(filter),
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
              child: Text(
                filter.label,
                style: AppText.bodyLarge(context).copyWith(
                  fontSize: 18.sp,
                  color: color,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
