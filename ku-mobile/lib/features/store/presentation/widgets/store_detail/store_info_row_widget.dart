import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class StoreInfoRowWidget extends StatelessWidget {
  final String label;
  final String value;

  const StoreInfoRowWidget({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100.w,
          child: Text(
            label,
            style: AppText.bodySmall(
              context,
            ).copyWith(color: AppColors.secondaryTextLight),
          ),
        ),
        Expanded(child: Text(value, style: AppText.bodyMedium(context))),
      ],
    );
  }
}

