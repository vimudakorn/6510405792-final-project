import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Form switch widget with label and status text
/// This widget provides a consistent switch field with label and optional status text
class FormSwitchWidget extends StatelessWidget {
  final String label;
  final bool value;
  final void Function(bool) onChanged;
  final String? activeLabel;
  final String? inactiveLabel;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool showStatusText;

  const FormSwitchWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.activeLabel,
    this.inactiveLabel,
    this.activeColor,
    this.inactiveColor,
    this.showStatusText = true,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = value
        ? (activeLabel ?? 'ลงขาย')
        : (inactiveLabel ?? 'ไม่ลงขาย');
    final statusColor = value
        ? (activeColor ?? AppColors.success)
        : (inactiveColor ?? AppColors.secondaryTextLight);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
              style: AppText.bodyMedium(context),
                  children: [
                    TextSpan(text: '$label: '),
                    TextSpan(
                      text: statusText,
                      style: AppText.bodyMedium(context).copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
            ),
          ],
        ),
      ],
    );
  }
}

