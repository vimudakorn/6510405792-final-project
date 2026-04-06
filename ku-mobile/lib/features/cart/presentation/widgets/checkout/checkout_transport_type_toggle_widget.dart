import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/transport_type.dart';

class CheckoutTransportTypeToggleWidget extends StatelessWidget {
  final TransportType selectedTransportType;
  final ValueChanged<TransportType> onTransportTypeChanged;
  final bool isDisabled;

  const CheckoutTransportTypeToggleWidget({
    super.key,
    required this.selectedTransportType,
    required this.onTransportTypeChanged,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: double.infinity,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.all(Radius.circular(12.r)),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildToggleButton(
                context: context,
                isSelected: selectedTransportType == TransportType.delivery,
                label: 'จัดส่ง',
                icon: Icons.delivery_dining,
                transportType: TransportType.delivery,
                onTap: () => onTransportTypeChanged(TransportType.delivery),
                isDark: isDark,
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: _buildToggleButton(
                context: context,
                isSelected: selectedTransportType == TransportType.pickup,
                label: 'สั่งไว้รับเลย',
                icon: Iconsax.bag_2,
                transportType: TransportType.pickup,
                onTap: () => onTransportTypeChanged(TransportType.pickup),
                isDark: isDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton({
    required BuildContext context,
    required bool isSelected,
    required String label,
    required IconData icon,
    required TransportType transportType,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    Color getSelectedColor() {
      if (!isSelected) return Colors.grey[600]!;
      switch (transportType) {
        case TransportType.delivery:
          return AppColors.primary;
        case TransportType.pickup:
          return const Color.fromARGB(255, 0, 100, 214);
      }
    }

    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.all(Radius.circular(8.r)),
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0,
        child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight)
              : Colors.transparent,
          borderRadius: BorderRadius.all(Radius.circular(8.r)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(icon, size: 25.sp, color: getSelectedColor()),
            SizedBox(width: 8.w),
            Text(
              label,
              style: AppText.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w900,
                color: getSelectedColor(),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

