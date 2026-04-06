import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/presentation/providers/store_list_filter_provider.dart';
import 'package:mobile_app/features/store/presentation/widgets/home_store/store_list_filter_bottom_sheet.dart';

/// Filter chips row above the store list: Filter icon, Open, Price, Order for pickup, Food type.
class StoreListFilterRowWidget extends ConsumerWidget {
  const StoreListFilterRowWidget({
    super.key,
    this.onFilterChanged,
    this.hidePickupOrderChip = false,
  });

  /// Called when filter state changes and list should refetch (e.g. after Open toggle or bottom sheet apply).
  final VoidCallback? onFilterChanged;

  /// When true, hides the "สั่งไว้รับเลย" chip (home is already in pickup browse mode).
  final bool hidePickupOrderChip;

  static const double _chipBorderRadius = 8;
  static const double _chipBorderWidth = 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterState = ref.watch(storeListFilterNotifierProvider);
    final secondaryColor = AppText.secondaryTextColor(context);
    final isOpenActive = filterState.openOnly;
    final hasPrice = filterState.priceLevels.isNotEmpty;
    final hasOrderType = filterState.orderType != null;
    final hasCategory = filterState.storeCategoryIds.isNotEmpty;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 16.w),
      child: Row(
        children: [
          _FilterChip(
            icon: Iconsax.setting_4_copy,
            color: filterState.hasActiveFilters
                ? AppColors.primary
                : secondaryColor,
            isActive: filterState.hasActiveFilters,
            onTap: () => _showFilterSheet(context, ref, FilterSheetMode.full),
          ),
          SizedBox(width: 8.w),
          _FilterChip(
            label: 'เปิดอยู่',
            color: isOpenActive ? AppColors.primary : secondaryColor,
            isActive: isOpenActive,
            onTap: () {
              ref
                  .read(storeListFilterNotifierProvider.notifier)
                  .toggleOpenOnly();
              onFilterChanged?.call();
            },
          ),
          SizedBox(width: 8.w),
          _FilterChip(
            label: 'ราคา',
            trailing: Icons.keyboard_arrow_down,
            color: hasPrice ? AppColors.primary : secondaryColor,
            isActive: hasPrice,
            onTap: () =>
                _showFilterSheet(context, ref, FilterSheetMode.priceOnly),
          ),
          if (!hidePickupOrderChip) ...[
            SizedBox(width: 8.w),
            _FilterChip(
              label: 'สั่งไว้รับเลย',
              color: hasOrderType ? AppColors.primary : secondaryColor,
              isActive: hasOrderType,
              onTap: () {
                ref
                    .read(storeListFilterNotifierProvider.notifier)
                    .toggleOrderType();
                onFilterChanged?.call();
              },
            ),
          ],
          SizedBox(width: 8.w),
          _FilterChip(
            label: 'ประเภทอาหาร',
            color: hasCategory ? AppColors.primary : secondaryColor,
            isActive: hasCategory,
            onTap: () =>
                _showFilterSheet(context, ref, FilterSheetMode.categoryOnly),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(
    BuildContext context,
    WidgetRef ref,
    FilterSheetMode mode,
  ) {
    final isFullMode = mode == FilterSheetMode.full;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: false,
      backgroundColor: isFullMode ? Colors.transparent : null,
      builder: (context) => StoreListFilterBottomSheet(
        mode: mode,
        onApply: () {
          Navigator.of(context).pop();
          onFilterChanged?.call();
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    this.label,
    this.icon,
    this.trailing,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final IconData? trailing;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          StoreListFilterRowWidget._chipBorderRadius,
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            border: Border.all(
              color: color,
              width: StoreListFilterRowWidget._chipBorderWidth,
            ),
            borderRadius: BorderRadius.circular(
              StoreListFilterRowWidget._chipBorderRadius,
            ),
            color: isActive ? color.withOpacity(0.1) : Colors.transparent,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 17.sp, color: color)],
              if (label != null) ...[
                if (icon != null) SizedBox(width: 6.w),
                Text(
                  label!,
                  style: AppText.bodySmall(context).copyWith(color: color),
                ),
              ],
              if (trailing != null) ...[
                SizedBox(width: 4.w),
                Icon(trailing, size: 18.sp, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
