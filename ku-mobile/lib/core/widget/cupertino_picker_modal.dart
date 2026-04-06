import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';

class CupertinoPickerModal extends StatelessWidget {
  final String title;
  final List<String> options;
  final int selectedIndex;
  final Function(int) onSelectedItemChanged;
  final VoidCallback onConfirm;
  final VoidCallback? onClose;

  const CupertinoPickerModal({
    super.key,
    required this.title,
    required this.options,
    required this.selectedIndex,
    required this.onSelectedItemChanged,
    required this.onConfirm,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(35.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            margin: EdgeInsets.symmetric(horizontal: 25.w),
            padding: EdgeInsets.only(top: 30.h, bottom: 20.h),
            decoration: BoxDecoration(
              color: CupertinoColors.systemBackground.resolveFrom(context),
              borderRadius: BorderRadius.vertical(top: Radius.circular(35.r)),
              border: Border(
                bottom: BorderSide(
                  color: CupertinoColors.separator.resolveFrom(context),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: AppText.h6(context).copyWith(
                    color: AppText.primaryTextColor(context),
                    decoration: TextDecoration.none,
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.fontFamily,
                  ),
                ),
                GestureDetector(
                  onTap: onClose ?? () => Navigator.pop(context),
                  child: Container(
                    width: 18.w,
                    height: 18.h,
                    decoration: BoxDecoration(
                      color: CupertinoColors.separator.resolveFrom(context),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 12.sp,
                      color: CupertinoColors.label.resolveFrom(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Picker
          Container(
            height: 130.h,
            padding: EdgeInsets.symmetric(horizontal: 25.w),
            child: CupertinoPicker(
              diameterRatio: 0.98,
              itemExtent: 35.h,
              selectionOverlay: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color.fromARGB(
                          255,
                          181,
                          181,
                          181,
                        ).withValues(alpha: 0.2)
                      : const Color.fromARGB(
                          255,
                          104,
                          104,
                          104,
                        ).withValues(alpha: 0.1),
                ),
              ),
              scrollController: FixedExtentScrollController(
                initialItem: selectedIndex,
              ),
              onSelectedItemChanged: onSelectedItemChanged,
              children: options
                  .map(
                    (name) => Center(
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.fontFamily,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          // Divider
          Divider(
            color: CupertinoColors.separator.resolveFrom(context),
            thickness: 0.5,
            height: 1,
          ),
          // Confirm Button
          Container(
            padding: EdgeInsets.all(16.w),
            margin: EdgeInsets.only(bottom: 15.h),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(28.r),
                onPressed: onConfirm,
                child: Text(
                  'ยืนยัน',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.fontFamily,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
