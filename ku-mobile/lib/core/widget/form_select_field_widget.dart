import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_text.dart';

/// A read-only form field that looks like [InputDecoration] (same style as
/// register page). Tapping opens a picker; use with [PickerBottomSheet]
/// or similar. Use for faculty, department, gender, etc.
class FormSelectFieldWidget extends StatelessWidget {
  const FormSelectFieldWidget({
    super.key,
    required this.label,
    this.value,
    this.hint,
    this.onTap,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final String? hint;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputTheme = theme.inputDecorationTheme;

    Widget field = InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        isEmpty: value == null || value!.isEmpty,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: 15.w,
            vertical: 11.h,
          ),
          hintText: hint,
          suffixIcon: IconButton(
            icon: const Icon(Icons.arrow_drop_down),
            onPressed: enabled ? onTap : null,
          ),
          errorStyle: AppText.inputError,
          border: inputTheme.border ?? _defaultBorder(context),
          enabledBorder: inputTheme.enabledBorder ?? _defaultBorder(context),
          focusedBorder:
              inputTheme.focusedBorder ?? _defaultFocusedBorder(context),
        ),
        child: Text(
          value ?? '',
          style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14.sp),
        ),
      ),
    );
    if (!enabled) {
      field = Opacity(opacity: 0.6, child: field);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w),
          child: Text(
            label,
            style: AppText.bodySmall(
              context,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(height: 6.h),
        field,
      ],
    );
  }

  InputBorder _defaultBorder(BuildContext context) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: Theme.of(context).dividerColor),
    );
  }

  InputBorder _defaultFocusedBorder(BuildContext context) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.primary,
        width: 2,
      ),
    );
  }
}
