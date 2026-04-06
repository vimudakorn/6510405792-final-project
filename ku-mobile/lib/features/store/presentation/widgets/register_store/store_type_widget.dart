import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/store_type.dart';

/// Widget for selecting store type
class StoreTypeWidget extends StatelessWidget {
  final StoreType? selectedType;
  final ValueChanged<StoreType> onTypeChanged;

  const StoreTypeWidget({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ประเภทการให้บริการ',
          style: AppText.h6(context).copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _StoreTypeOption(
                type: StoreType.deliveryOnly,
                label: 'จัดส่งเท่านั้น',
                icon: Icons.motorcycle,
                isSelected: selectedType == StoreType.deliveryOnly,
                onTap: () => onTypeChanged(StoreType.deliveryOnly),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _StoreTypeOption(
                type: StoreType.pickupOnly,
                label: 'รับที่ร้านเท่านั้น',
                icon: Icons.shopping_bag,
                isSelected: selectedType == StoreType.pickupOnly,
                onTap: () => onTypeChanged(StoreType.pickupOnly),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _StoreTypeOption(
                type: StoreType.both,
                label: 'ทั้งสองแบบ',
                icon: Icons.store,
                isSelected: selectedType == StoreType.both,
                onTap: () => onTypeChanged(StoreType.both),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StoreTypeOption extends StatelessWidget {
  final StoreType type;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _StoreTypeOption({
    required this.type,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey.shade300,
            width: isSelected ? 1 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
              size: 24.sp,
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: AppText.bodySmall(context).copyWith(
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
