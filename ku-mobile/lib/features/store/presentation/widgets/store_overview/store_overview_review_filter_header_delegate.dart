import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_overview/store_overview_review_summary_section_widget.dart';

class StoreOverviewReviewFilterHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  StoreOverviewReviewFilterHeaderDelegate({
    required this.selectedReviewFilterIndex,
    required this.onReviewFilterSelected,
    required this.height,
  });

  final int selectedReviewFilterIndex;
  final ValueChanged<int> onReviewFilterSelected;
  final double height;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: StoreOverviewReviewFilterChips(
                  selectedReviewFilterIndex: selectedReviewFilterIndex,
                  onReviewFilterSelected: onReviewFilterSelected,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(
    covariant StoreOverviewReviewFilterHeaderDelegate oldDelegate,
  ) {
    return oldDelegate.selectedReviewFilterIndex !=
            selectedReviewFilterIndex ||
        oldDelegate.onReviewFilterSelected != onReviewFilterSelected ||
        oldDelegate.height != height;
  }
}

