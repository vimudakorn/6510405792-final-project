import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/features/review/domain/entities/store_review_item.dart';
import 'package:mobile_app/features/review/presentation/state/store_review_page_list_state.dart';

class StoreOverviewReviewListSectionWidget extends StatelessWidget {
  const StoreOverviewReviewListSectionWidget({
    super.key,
    required this.reviewsAsync,
  });

  final AsyncValue<StoreReviewPageListState> reviewsAsync;

  @override
  Widget build(BuildContext context) {
    final reviewsState = reviewsAsync.valueOrNull;
    final reviews = reviewsState?.reviews ?? const [];
    final isLoadingMore = reviewsState?.isLoadingMore ?? false;

    if (reviewsAsync.isLoading && reviews.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reviewsAsync.hasError) {
      return Center(
        child: Text(
          'โหลดรีวิวไม่สำเร็จ',
          style: AppText.bodySmall(context).copyWith(color: AppColors.error),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (reviews.isEmpty) {
      return Center(
        child: Text(
          'ยังไม่มีรีวิว',
          style: AppText.bodySmall(context).copyWith(
            color: AppText.secondaryTextColor(context),
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        SizedBox(height: 16.h),
        ...reviews.asMap().entries.expand((e) {
          final index = e.key;
          final item = e.value;
          return <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: _StoreReviewListItem(item: item),
            ),
            if (index != reviews.length - 1)
              Divider(height: 12.h, thickness: 1, color: Colors.grey[300]),
          ];
        }),
        if (isLoadingMore) ...[
          SizedBox(height: 12.h),
          const Center(child: CircularProgressIndicator()),
        ],
        SizedBox(height: 16.h),
      ],
    );
  }
}

class _StoreReviewListItem extends StatelessWidget {
  const _StoreReviewListItem({required this.item});

  final StoreReviewItem item;

  @override
  Widget build(BuildContext context) {
    final reviewerName = item.reviewerName;
    final createdAt = item.createdAt;
    final comment = item.comment;
    final stars = item.stars;
    final relativeDate = DateTimeUtils.formatRelativeDate(
      DateTimeUtils.parseUtc(createdAt),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                reviewerName.isEmpty ? 'ผู้ใช้งาน' : reviewerName,
                style: AppText.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(5, (index) {
                final isActive = index + 1 <= stars;
                return Padding(
                  padding: EdgeInsets.only(right: index == 4 ? 0 : 1.w),
                  child: Icon(
                    Icons.star,
                    size: 16.sp,
                    color: isActive ? Colors.amber : Colors.grey[400],
                  ),
                );
              }),
            ),
            SizedBox(width: 8.w),
            Text(
              relativeDate,
              style: AppText.bodySmall(context).copyWith(
                color: AppText.secondaryTextColor(context),
              ),
            ),
          ],
        ),
        if (comment != null && comment.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Text(
            comment,
            style: AppText.bodySmall(context).copyWith(
              color: Colors.grey[800],
              fontSize: 13.sp,
            ),
          ),
        ],
      ],
    );
  }
}

