import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';

class StoreOverviewReviewSummarySectionWidget extends StatelessWidget {
  const StoreOverviewReviewSummarySectionWidget({
    super.key,
    required this.store,
  });

  final Store store;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 12.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: average rating + total reviews (narrower)
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        store.rating.toStringAsFixed(1),
                        style: AppText.h3(context)
                            .copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    '${store.reviewsCount} เรตติ้ง',
                    style: AppText.bodyMedium(context).copyWith(
                      color: AppText.secondaryTextColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            // Right: per-star distribution (5 -> 1) (wider)
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int star = 5; star >= 1; star--)
                    _buildStarRow(context, store, star),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class StoreOverviewReviewFilterChips extends StatelessWidget {
  const StoreOverviewReviewFilterChips({
    super.key,
    required this.selectedReviewFilterIndex,
    required this.onReviewFilterSelected,
  });

  final int selectedReviewFilterIndex;
  final ValueChanged<int> onReviewFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.start,
      spacing: 8.w,
      runSpacing: 8.h,
      children: List.generate(5, (i) {
        // 5 -> 1 (right-to-left numeric order) with WrapAlignment.start.
        final star = 5 - i;
        final selected = selectedReviewFilterIndex == star;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999.r),
            onTap: () => onReviewFilterSelected(star),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(999.r),
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.grey[400]!,
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$star',
                    style: AppText.bodySmall(context).copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white
                          : AppText.primaryTextColor(context),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    selected ? Icons.star : Icons.star_border,
                    size: 16.sp,
                    color: selected
                        ? Colors.white
                        : AppText.primaryTextColor(context),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

Widget _buildStarRow(BuildContext context, Store store, int star) {
  int count;
  switch (star) {
    case 1:
      count = store.star1Count;
      break;
    case 2:
      count = store.star2Count;
      break;
    case 3:
      count = store.star3Count;
      break;
    case 4:
      count = store.star4Count;
      break;
    case 5:
    default:
      count = store.star5Count;
      break;
  }

  final totalReviews = [
    store.star1Count,
    store.star2Count,
    store.star3Count,
    store.star4Count,
    store.star5Count,
  ].fold<int>(0, (sum, v) => sum + v);
  final safeTotal = totalReviews > 0 ? totalReviews : 1;
  final ratio = count / safeTotal;

  return Padding(
    padding: EdgeInsets.only(bottom: 4.h),
    child: Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        // Five star icons, yellow up to [star], grey for the rest
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (index) {
            final level = index + 1;
            final isActive = level <= star;
            return Padding(
              padding: EdgeInsets.only(left: index == 0 ? 0 : 2.w),
              child: Icon(
                Icons.star,
                size: 14.sp,
                color: isActive ? Colors.amber : AppColors.secondaryTextLight,
              ),
            );
          }),
        ),
        SizedBox(width: 8.w),
        // Horizontal bar showing proportion of this star vs total
        Expanded(
          child: SizedBox(
            height: 3.h,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.secondaryTextLight.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: ratio.clamp(0.0, 1.0),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          '$count',
          style: AppText.bodySmall(context).copyWith(
            color: AppText.secondaryTextColor(context),
          ),
        ),
      ],
    ),
  );
}

