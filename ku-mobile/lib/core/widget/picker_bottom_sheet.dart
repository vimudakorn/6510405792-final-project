import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum PickerMode {
  wheel,
  list,
}

/// Shared bottom sheet for selecting one option. Same style as the gender
/// picker on register page: header with title + close, content (wheel or list),
/// divider, and "Confirm" button. Use for register (gender), rider (faculty/department), etc.
class PickerBottomSheet extends StatefulWidget {
  const PickerBottomSheet({
    super.key,
    required this.title,
    required this.options,
    this.initialIndex = 0,
    this.mode = PickerMode.list,
  });

  final String title;
  final List<String> options;
  final int initialIndex;
  final PickerMode mode;

  /// Shows the picker and returns the selected value when user taps "Confirm",
  /// or null if dismissed without confirming.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required List<String> options,
    int initialIndex = 0,
    PickerMode mode = PickerMode.list,
  }) {
    if (options.isEmpty) return Future.value(null);
    final index = initialIndex.clamp(0, options.length - 1);
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PickerBottomSheet(
        title: title,
        options: options,
        initialIndex: index,
        mode: mode,
      ),
    );
  }

  @override
  State<PickerBottomSheet> createState() => _PickerBottomSheetState();
}

class _PickerBottomSheetState extends State<PickerBottomSheet> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, widget.options.length - 1);
  }

  void _onConfirm() {
    Navigator.pop(context, widget.options[_selectedIndex]);
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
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
            widget.title,
            style: AppText.h6(context).copyWith(
              color: AppText.primaryTextColor(context),
              decoration: TextDecoration.none,
              fontWeight: FontWeight.w600,
              fontSize: 16.sp,
              fontFamily: Theme.of(context).textTheme.headlineMedium?.fontFamily,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
    );
  }

  Widget _buildContent(BuildContext context) {
    if (widget.mode == PickerMode.wheel) {
      return Container(
        height: 130.h,
        padding: EdgeInsets.symmetric(horizontal: 25.w),
        child: CupertinoPicker(
          diameterRatio: 0.98,
          itemExtent: 35.h,
          selectionOverlay: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color.fromARGB(255, 181, 181, 181).withValues(alpha: 0.2)
                  : const Color.fromARGB(255, 104, 104, 104).withValues(alpha: 0.1),
            ),
          ),
          scrollController: FixedExtentScrollController(initialItem: _selectedIndex),
          onSelectedItemChanged: (index) {
            setState(() => _selectedIndex = index);
          },
          children: widget.options
              .map(
                (name) => Center(
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      );
    }

    // List mode
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 400.h),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: widget.options.length,
        itemBuilder: (context, index) {
          final item = widget.options[index];
          final isSelected = index == _selectedIndex;
          return ListTile(
            title: Text(
              item,
              style: TextStyle(
                fontSize: 16.sp,
                fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
                fontWeight: isSelected ? FontWeight.w600 : null,
                color: isSelected ? AppColors.primary : null,
              ),
            ),
            onTap: () => setState(() => _selectedIndex = index),
          );
        },
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 15.h),
      child: SizedBox(
        width: double.infinity,
        child: CupertinoButton(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(28.r),
          onPressed: _onConfirm,
          child: Text(
            'ยืนยัน',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
            ),
          ),
        ),
      ),
    );
  }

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
          _buildHeader(context),
          _buildContent(context),
          Divider(
            color: CupertinoColors.separator.resolveFrom(context),
            thickness: 0.5,
            height: 1,
          ),
          _buildConfirmButton(context),
        ],
      ),
    );
  }
}
