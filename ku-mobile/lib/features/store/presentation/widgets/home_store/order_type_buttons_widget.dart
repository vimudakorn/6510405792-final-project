import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

enum OrderType { delivery, pickup }

class OrderTypeButtonsWidget extends StatelessWidget {
  final OrderType selectedType;
  final ValueChanged<OrderType>? onTypeChanged;

  /// When set (e.g. home pickup browse), used for filled/outlined accents instead of [AppColors.primary].
  final Color? accentColor;

  const OrderTypeButtonsWidget({
    super.key,
    this.selectedType = OrderType.delivery,
    this.onTypeChanged,
    this.accentColor,
  });

  Color get _accent => accentColor ?? AppColors.primary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          height: 30.h,
          child: _OrderTypeButton(
            selected: selectedType == OrderType.delivery,
            accent: _accent,
            icon: Icons.motorcycle,
            label: 'จัดส่ง',
            onPressed: () => onTypeChanged?.call(OrderType.delivery),
          ),
        ),
        SizedBox(width: 8.w),
        SizedBox(
          height: 30.h,
          child: _OrderTypeButton(
            selected: selectedType == OrderType.pickup,
            accent: _accent,
            icon: Icons.shopping_bag,
            label: 'สั่งไว้รับเลย',
            onPressed: () => onTypeChanged?.call(OrderType.pickup),
          ),
        ),
      ],
    );
  }
}

class _OrderTypeButton extends StatelessWidget {
  const _OrderTypeButton({
    required this.selected,
    required this.accent,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool selected;
  final Color accent;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const inactiveForeground = Colors.white;
    final labelStyle = AppText.bodySmallDefault.copyWith(
      color: selected ? AppColors.primaryTextDark : inactiveForeground,
    );
    if (selected) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: AppColors.primaryTextDark),
        label: Text(label, style: labelStyle),
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          elevation: 0,
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: inactiveForeground),
      label: Text(label, style: labelStyle),
      style: OutlinedButton.styleFrom(
        foregroundColor: inactiveForeground,
        side: const BorderSide(color: inactiveForeground),
        padding: EdgeInsets.symmetric(horizontal: 12.w),
      ),
    );
  }
}
