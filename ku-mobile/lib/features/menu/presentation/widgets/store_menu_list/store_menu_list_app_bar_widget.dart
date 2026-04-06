import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_shimmer.dart';
import 'package:mobile_app/core/theme/app_text.dart';

/// SliverAppBar for store menu list page.
/// Transparent when at top; shows title and solid background after [scrollThreshold].
class StoreMenuListAppBarWidget extends StatelessWidget {
  final bool showTitle;
  final String? title;
  final bool isTitleLoading;
  final VoidCallback onBack;
  final VoidCallback? onMoreTap;

  const StoreMenuListAppBarWidget({
    super.key,
    required this.showTitle,
    this.title,
    this.isTitleLoading = false,
    required this.onBack,
    this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final backgroundColor = showTitle ? scaffoldBg : Colors.transparent;

    Widget titleWidget = const SizedBox.shrink();
    if (showTitle) {
      if (isTitleLoading) {
        final shimmerColors = AppShimmer.colors(context);
        // Match AppText.h5 approximate height and typical store name width
        titleWidget = AppShimmer.pattern(
          context: context,
          pattern: ShimmerAnimationPattern.shimmerLtr,
          child: Container(
            height: 22.h,
            width: 200.w,
            decoration: BoxDecoration(
              color: shimmerColors.skeleton,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        );
      } else if (title != null && title!.isNotEmpty) {
        titleWidget = Text(
          title!,
          style: AppText.h5(context).copyWith(
            fontWeight: FontWeight.w600,
            color: AppText.primaryTextColor(context),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      }
    }

    return SliverAppBar(
      expandedHeight: kToolbarHeight,
      collapsedHeight: kToolbarHeight,
      pinned: true,
      snap: false,
      floating: true,
      backgroundColor: backgroundColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      actionsPadding: EdgeInsets.only(right: 4.w),
      leading: Padding(
        padding: EdgeInsets.only(left: 8.w),
        child: Center(
          child: Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onBack,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: EdgeInsets.all(10.w),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: 20.sp,
                  color: AppText.primaryTextColor(context),
                ),
              ),
            ),
          ),
        ),
      ),
      title: titleWidget,
      titleSpacing: 0,
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 8.w),
          child: Center(
            child: Material(
              color: Theme.of(context).scaffoldBackgroundColor,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onMoreTap ?? () {},
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Transform.rotate(
                    angle: math.pi / 2,
                    child: Icon(
                      Iconsax.more_copy,
                      size: 18.sp,
                      color: AppText.primaryTextColor(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: const FlexibleSpaceBar(
        background: ColoredBox(color: Colors.transparent),
      ),
    );
  }
}
