import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/presentation/providers/store_categories_provider.dart';
import 'package:mobile_app/features/store/presentation/providers/store_list_filter_provider.dart';
import 'package:mobile_app/features/store/presentation/state/store_list_filter_state.dart';

enum FilterSheetMode { full, priceOnly, orderTypeOnly, categoryOnly }

/// Price level labels and THB ranges for API (min_price, max_price).
/// Level 1 = 0-50 THB, 2 = 51-100 THB, 3 = 101-150 THB, 4 = 151-200 THB, 5 = 201+ THB
const List<({String label, int minPrice, int maxPrice})> kPriceLevels = [
  (label: '฿', minPrice: 0, maxPrice: 50),
  (label: '฿฿', minPrice: 51, maxPrice: 100),
  (label: '฿฿฿', minPrice: 101, maxPrice: 150),
  (label: '฿฿฿฿', minPrice: 151, maxPrice: 200),
  (label: '฿฿฿฿฿', minPrice: 201, maxPrice: 9999),
];

class StoreListFilterBottomSheet extends ConsumerStatefulWidget {
  const StoreListFilterBottomSheet({
    super.key,
    required this.mode,
    required this.onApply,
  });

  final FilterSheetMode mode;
  final VoidCallback onApply;

  @override
  ConsumerState<StoreListFilterBottomSheet> createState() =>
      _StoreListFilterBottomSheetState();
}

class _StoreListFilterBottomSheetState
    extends ConsumerState<StoreListFilterBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(storeListFilterNotifierProvider);
    final title = _titleForMode(widget.mode);
    final showOpenOnly = widget.mode == FilterSheetMode.full;
    final showPrice =
        widget.mode == FilterSheetMode.full ||
        widget.mode == FilterSheetMode.priceOnly;
    final showOrderType =
        widget.mode == FilterSheetMode.full ||
        widget.mode == FilterSheetMode.orderTypeOnly;
    final showCategory =
        widget.mode == FilterSheetMode.full ||
        widget.mode == FilterSheetMode.categoryOnly;

    final isFullMode = widget.mode == FilterSheetMode.full;

    Widget buildScrollContent(ScrollController scrollController) {
      return MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isFullMode) ...[
                  _buildSheetHeader(context, title),
                  SizedBox(height: 16.h),
                ],
                Expanded(
                  child: _ListViewScrollWhenNeeded(
                    controller: scrollController,
                    children: [
                      if (showOpenOnly) ...[
                        SizedBox(height: 12.h),
                        _buildOpenOnlySection(filterState),
                      ],
                      if (showPrice) _buildPriceSection(filterState),
                      if (showOrderType) _buildOrderTypeSection(filterState),
                      if (showCategory) _buildCategorySection(filterState),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                _buildFilterActionRow(context, filterState),
              ],
            ),
          ),
        ),
      );
    }

    if (isFullMode) {
      final screenHeight = MediaQuery.sizeOf(context).height;
      const double sheetHeightFraction = 0.85;
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: screenHeight * sheetHeightFraction,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSheetHeader(context, title),
                    Expanded(
                      child: DraggableScrollableSheet(
                        initialChildSize: 1.0,
                        minChildSize: 0.5,
                        maxChildSize: 1.0,
                        expand: true,
                        builder: (context, scrollController) =>
                            buildScrollContent(scrollController),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    final screenHeight = MediaQuery.sizeOf(context).height;
    const double nonFullSheetHeightFraction = 0.85;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomBarDividerColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    return SizedBox(
      height: screenHeight * nonFullSheetHeightFraction,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSheetHeader(context, title),
              SizedBox(height: 16.h),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showOpenOnly) _buildOpenOnlySection(filterState),
                      if (showPrice) _buildPriceSection(filterState),
                      if (showOrderType) _buildOrderTypeSection(filterState),
                      if (showCategory) _buildCategorySection(filterState),
                    ],
                  ),
                ),
              ),
              Material(
                elevation: 8,
                color: Theme.of(context).colorScheme.surface,
                shadowColor: Colors.black26,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: bottomBarDividerColor,
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                        child: _buildFilterActionRow(context, filterState),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _titleForMode(FilterSheetMode mode) {
    switch (mode) {
      case FilterSheetMode.full:
        return 'ตัวกรอง';
      case FilterSheetMode.priceOnly:
        return 'ราคา';
      case FilterSheetMode.orderTypeOnly:
        return 'ประเภทออเดอร์';
      case FilterSheetMode.categoryOnly:
        return 'ประเภทอาหาร';
    }
  }

  Widget _buildSheetHeader(BuildContext context, String title) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 6.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppText.h5(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold, fontSize: 20.sp),
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, size: 24.sp, color: color),
                onPressed: () => Navigator.of(context).pop(),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 40.w, minHeight: 40.w),
              ),
            ],
          ),
        ),
        Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }

  static const double _actionButtonBorderRadius = 6;
  static const double _actionButtonMinHeight = 37;

  Widget _buildFilterActionRow(
    BuildContext context,
    StoreListFilterState filterState,
  ) {
    final hasActive = filterState.hasActiveFilters;
    final surface = Theme.of(context).colorScheme.surface;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_actionButtonBorderRadius),
    );
    final clearBgDisabled = Color.lerp(surface, Colors.black, 0.06)!;
    final clearBgEnabled = Color.lerp(
      surface,
      Colors.black,
      Theme.of(context).brightness == Brightness.dark ? 0.18 : 0.12,
    )!;
    final showClearButton = widget.mode == FilterSheetMode.full;
    return Row(
      children: [
        if (showClearButton) ...[
          Expanded(
            child: SizedBox(
              height: _actionButtonMinHeight.h,
              child: FilledButton(
                onPressed: hasActive
                    ? () => ref
                          .read(storeListFilterNotifierProvider.notifier)
                          .reset()
                    : null,
                style: FilledButton.styleFrom(
                  shape: buttonShape,
                  side: BorderSide.none,
                  backgroundColor: hasActive ? clearBgEnabled : clearBgDisabled,
                  disabledBackgroundColor: clearBgDisabled,
                  foregroundColor: AppText.primaryTextColor(context),
                  disabledForegroundColor: AppText.primaryTextColor(
                    context,
                  ).withOpacity(0.6),
                ),
                child: Text(
                  'ล้างค่า',
                  style: AppText.bodyMedium(context).copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                    color: hasActive
                        ? AppText.primaryTextColor(context)
                        : AppText.primaryTextColor(context).withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
        ],
        Expanded(
          child: SizedBox(
            height: _actionButtonMinHeight.h,
            child: FilledButton(
              onPressed: widget.onApply,
              style: FilledButton.styleFrom(
                shape: buttonShape,
                foregroundColor: AppColors.white,
              ),
              child: Text(
                'ค้นหา',
                style: AppText.bodyLarge(context).copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOpenOnlySection(StoreListFilterState filterState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'ร้านอาหารที่เปิดเท่านั้น',
                style: AppText.bodyMedium(context).copyWith(fontSize: 15.sp),
              ),
            ),
            Checkbox(
              value: filterState.openOnly,
              onChanged: (v) {
                ref
                    .read(storeListFilterNotifierProvider.notifier)
                    .setOpenOnly(v ?? false);
              },
            ),
          ],
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildPriceSection(StoreListFilterState filterState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.mode == FilterSheetMode.full) ...[
          Text(
            'ราคา',
            style: AppText.bodyMedium(
              context,
            ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
          ),
          SizedBox(height: 8.h),
        ],
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: kPriceLevels.asMap().entries.map((e) {
            final levelIndex = e.key;
            final level = e.value;
            final levelNum = levelIndex + 1; // 1-5
            final isSelected = filterState.priceLevels.contains(levelNum);
            return FilterChip(
              label: Text(
                level.label,
                style: AppText.bodyMedium(context).copyWith(
                  fontSize: 15.sp,
                  color: isSelected
                      ? AppColors.primary
                      : AppText.primaryTextColor(context),
                ),
              ),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) {
                ref
                    .read(storeListFilterNotifierProvider.notifier)
                    .togglePriceLevel(levelNum);
              },
            );
          }).toList(),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildOrderTypeSection(StoreListFilterState filterState) {
    final isPickup = filterState.orderType == StoreType.pickupOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.mode == FilterSheetMode.full) ...[
          SizedBox(height: 8.h),
          Text(
            'ประเภทออเดอร์',
            style: AppText.bodyMedium(
              context,
            ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
          ),
          SizedBox(height: 8.h),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                'สั่งไว้รับเลย',
                style: AppText.bodyMedium(context).copyWith(fontSize: 15.sp),
              ),
            ),
            Checkbox(
              value: isPickup,
              onChanged: (v) {
                ref
                    .read(storeListFilterNotifierProvider.notifier)
                    .setOrderType(v == true ? StoreType.pickupOnly : null);
              },
            ),
          ],
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildCategorySection(StoreListFilterState filterState) {
    final categoriesAsync = ref.watch(storeCategoriesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.mode == FilterSheetMode.full) ...[
          Text(
            'ประเภทอาหาร',
            style: AppText.bodyMedium(
              context,
            ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
          ),
          SizedBox(height: 8.h),
        ],
        categoriesAsync.when(
          data: (categories) {
            if (categories.isEmpty) {
              return Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: Text(
                  'ไม่พบประเภทอาหาร',
                  style: AppText.bodyMedium(context).copyWith(fontSize: 15.sp),
                ),
              );
            }
            return Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: categories.map((c) {
                final isSelected = filterState.storeCategoryIds.contains(
                  c.storeCategoryId,
                );
                return FilterChip(
                  label: Text(
                    c.storeCategoryName,
                    style: AppText.bodyMedium(context).copyWith(
                      fontSize: 15.sp,
                      color: isSelected
                          ? AppColors.primary
                          : AppText.primaryTextColor(context),
                    ),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected: (_) {
                    ref
                        .read(storeListFilterNotifierProvider.notifier)
                        .toggleStoreCategoryId(c.storeCategoryId);
                  },
                );
              }).toList(),
            );
          },
          loading: () => Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Center(
              child: SizedBox(
                width: 28.w,
                height: 28.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (_, _) => Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Text(
              'โหลดประเภทอาหารไม่สำเร็จ',
              style: AppText.bodyMedium(context).copyWith(fontSize: 15.sp),
            ),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }
}

/// ListView that disables scrolling when content does not overflow.
class _ListViewScrollWhenNeeded extends StatefulWidget {
  const _ListViewScrollWhenNeeded({
    required this.controller,
    required this.children,
  });

  final ScrollController controller;
  final List<Widget> children;

  @override
  State<_ListViewScrollWhenNeeded> createState() =>
      _ListViewScrollWhenNeededState();
}

class _ListViewScrollWhenNeededState extends State<_ListViewScrollWhenNeeded> {
  ScrollPhysics? _physics;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(_checkScrollExtent);
  }

  @override
  void didUpdateWidget(covariant _ListViewScrollWhenNeeded oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback(_checkScrollExtent);
  }

  void _checkScrollExtent(_) {
    if (!mounted) return;
    if (widget.controller.hasClients &&
        widget.controller.position.maxScrollExtent <= 0) {
      setState(() => _physics = const NeverScrollableScrollPhysics());
    } else if (_physics != null) {
      setState(() => _physics = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: widget.controller,
      physics: _physics ?? const BouncingScrollPhysics(),
      children: widget.children,
    );
  }
}
