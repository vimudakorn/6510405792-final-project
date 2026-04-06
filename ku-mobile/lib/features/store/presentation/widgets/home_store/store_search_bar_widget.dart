import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class StoreSearchBarWidget extends StatefulWidget {
  final ValueChanged<String>? onSearchChanged;
  final String? initialValue;
  final TextEditingController? controller;
  final String? hintText;
  final Color? fillColor;

  /// When true, shows loading indicator (e.g. while store list is fetching).
  final bool? isLoading;

  /// Debounce duration before [onSearchChanged] is called. Default 1.8 seconds.
  final Duration debounceDuration;

  /// When set, shows a spin wheel icon on the right; tap opens the fortune wheel.
  final VoidCallback? onSpinWheelTap;

  const StoreSearchBarWidget({
    super.key,
    this.onSearchChanged,
    this.initialValue,
    this.controller,
    this.hintText,
    this.fillColor,
    this.isLoading,
    this.debounceDuration = const Duration(milliseconds: 800),
    this.onSpinWheelTap,
  });

  @override
  State<StoreSearchBarWidget> createState() => _StoreSearchBarWidgetState();
}

class _StoreSearchBarWidgetState extends State<StoreSearchBarWidget> {
  TextEditingController? _internalController;
  Timer? _debounceTimer;
  bool _isDebouncing = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _internalController?.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounceTimer?.cancel();
    setState(() => _isDebouncing = true);
    _debounceTimer = Timer(widget.debounceDuration, () {
      if (!mounted) return;
      setState(() => _isDebouncing = false);
      widget.onSearchChanged?.call(value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final showIndicator = _isDebouncing || (widget.isLoading == true);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: SizedBox(
        height: 45.h,
        child: TextField(
          controller: widget.controller ?? _internalController,
          onChanged: _onChanged,
          decoration: InputDecoration(
            hintText: widget.hintText ?? 'ค้นหาร้านหรือเมนูอาหาร...',
            prefixIconConstraints: BoxConstraints(
              minWidth: 37.w,
              maxWidth: 37.w,
              minHeight: 28.h,
              maxHeight: 28.h,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: showIndicator
                  ? Center(
                      child: SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.hintColor,
                        ),
                      ),
                    )
                  : Icon(
                      Iconsax.search_normal_1_copy,
                      size: 22.sp,
                      color: theme.hintColor,
                    ),
            ),
            suffixIconConstraints: BoxConstraints(
              minWidth: 37.w,
              maxWidth: 37.w,
              minHeight: 28.h,
              maxHeight: 28.h,
            ),
            suffixIcon: widget.onSpinWheelTap != null
                ? Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Iconsax.gift,
                        size: 22.sp,
                        color: theme.hintColor,
                      ),
                      onPressed: widget.onSpinWheelTap,
                    ),
                  )
                : null,
            contentPadding: EdgeInsets.fromLTRB(12.w, 0.h, 12.w, 0.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor:
                widget.fillColor ??
                (isDark ? theme.scaffoldBackgroundColor : Colors.white),
          ),
        ),
      ),
    );
  }
}
