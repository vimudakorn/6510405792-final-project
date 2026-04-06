import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_app/features/review/presentation/state/store_review_page_list_state.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_overview/store_overview_review_filter_header_delegate.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_overview/store_overview_review_list_section_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_overview/store_overview_review_summary_section_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_overview/store_overview_store_info_section_widget.dart';

class StoreOverviewBodyWidget extends StatelessWidget {
  const StoreOverviewBodyWidget({
    super.key,
    required this.scrollController,
    required this.scrollViewKey,
    required this.reviewSummaryStartKey,
    required this.store,
    required this.reviewsAsync,
    required this.selectedReviewFilterIndex,
    required this.onReviewFilterSelected,
  });

  final ScrollController scrollController;
  final GlobalKey scrollViewKey;
  final GlobalKey reviewSummaryStartKey;
  final Store store;
  final AsyncValue<StoreReviewPageListState> reviewsAsync;
  final int selectedReviewFilterIndex;
  final ValueChanged<int> onReviewFilterSelected;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: scrollViewKey,
      controller: scrollController,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: 16.h)),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverToBoxAdapter(
            child: StoreOverviewStoreInfoSectionWidget(store: store),
          ),
        ),
        SliverToBoxAdapter(
          child: Divider(
            height: 14.h,
            thickness: 14.h,
            color: Colors.grey[200],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverToBoxAdapter(
            child: Container(
              key: reviewSummaryStartKey,
              child: StoreOverviewReviewSummarySectionWidget(store: store),
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: StoreOverviewReviewFilterHeaderDelegate(
            selectedReviewFilterIndex: selectedReviewFilterIndex,
            onReviewFilterSelected: onReviewFilterSelected,
            height: 50.h,
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: ConstrainedBox(
            // Ensure the visible review area doesn't shrink too much
            // when there are few/no reviews.
            constraints: BoxConstraints(
              minHeight: MediaQuery.sizeOf(context).height * 0.8,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: StoreOverviewReviewListSectionWidget(
                reviewsAsync: reviewsAsync,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

