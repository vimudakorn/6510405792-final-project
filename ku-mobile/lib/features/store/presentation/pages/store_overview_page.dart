// ignore_for_file: unused_element
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/extensions/string_extensions.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/review/domain/entities/store_review_item.dart';
import 'package:mobile_app/features/review/presentation/controllers/store_reviews_controller.dart';
import 'package:mobile_app/features/review/presentation/state/store_review_page_list_state.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';
import 'package:mobile_app/features/order/presentation/widgets/order_detail/order_detail_store_action_badge_widget.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_overview/store_overview_segment_bar.dart';
import 'package:mobile_app/features/store/presentation/widgets/store_overview/store_overview_body_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class StoreOverviewPage extends ConsumerStatefulWidget {
  const StoreOverviewPage({super.key, required this.store});

  final Store store;

  @override
  ConsumerState<StoreOverviewPage> createState() => _StoreOverviewPageState();
}

class _StoreOverviewPageState extends ConsumerState<StoreOverviewPage> {
  static const double _scrollSpyThreshold = 50;
  static const double _loadMoreThreshold = 200;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _keyScrollView = GlobalKey();
  final GlobalKey _keyReviewSummaryStart = GlobalKey();

  int _selectedSegment = 0;
  double _sectionReviewsOffset = 0;
  // Review filter:
  // - 0 = all (q = '')
  // - 1..5 = star filter (q = 'stars=<n>')
  int _selectedReviewFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureSectionOffsets();
      ref
          .read(storeReviewsControllerProvider(widget.store.storeId).notifier)
          .findStoreReviewsPaging(
            page: 1,
            pageSize: 5,
            search: '',
            sortField: 'created_at',
            sortType: 'desc',
          );
    });
  }

  Future<void> _refreshStoreReviews() async {
    final storeId = widget.store.storeId;
    final search = _selectedReviewFilterIndex == 0
        ? ''
        : 'stars=$_selectedReviewFilterIndex';
    await ref
        .read(storeReviewsControllerProvider(storeId).notifier)
        .findStoreReviewsPaging(
          page: 1,
          pageSize: 5,
          search: search,
          sortField: 'created_at',
          sortType: 'desc',
        );
  }

  void _onReviewFilterSelected(int index) {
    // If tapping the active filter, turn it off (back to "all").
    final next = _selectedReviewFilterIndex == index ? 0 : index;
    setState(() => _selectedReviewFilterIndex = next);
    _refreshStoreReviews();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _measureSectionOffsets() {
    final scrollBox = _keyScrollView.currentContext?.findRenderObject();
    final reviewBox = _keyReviewSummaryStart.currentContext?.findRenderObject();

    if (scrollBox is RenderBox && reviewBox is RenderBox && mounted) {
      final scrollDy = scrollBox.localToGlobal(Offset.zero).dy;
      final reviewDy = reviewBox.localToGlobal(Offset.zero).dy;
      setState(() {
        _sectionReviewsOffset = reviewDy - scrollDy;
      });
    }
  }

  void _onScroll() {
    if (!mounted) return;
    if (_sectionReviewsOffset <= 0) return;
    final offset = _scrollController.offset;
    final next = offset < _sectionReviewsOffset - _scrollSpyThreshold ? 0 : 1;
    if (next != _selectedSegment) {
      setState(() => _selectedSegment = next);
    }
  }

  void _onSegmentTap(int index) {
    if (index == 0) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      final ctx = _keyReviewSummaryStart.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.0,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final reviewsAsync = ref.watch(
      storeReviewsControllerProvider(store.storeId),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'รายละเอียดร้านอาหาร',
          style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          StoreOverviewSegmentBar(
            selectedIndex: _selectedSegment,
            onSegmentTap: _onSegmentTap,
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                final state = ref
                    .read(storeReviewsControllerProvider(store.storeId))
                    .valueOrNull;
                if (state == null || !state.hasMore || state.isLoadingMore) {
                  return false;
                }
                final metrics = notification.metrics;
                if (metrics.pixels >=
                    metrics.maxScrollExtent - _loadMoreThreshold) {
                  ref
                      .read(
                        storeReviewsControllerProvider(store.storeId).notifier,
                      )
                      .loadMoreStoreReviews();
                }
                return false;
              },
              child: StoreOverviewBodyWidget(
                scrollController: _scrollController,
                scrollViewKey: _keyScrollView,
                reviewSummaryStartKey: _keyReviewSummaryStart,
                store: store,
                reviewsAsync: reviewsAsync,
                selectedReviewFilterIndex: _selectedReviewFilterIndex,
                onReviewFilterSelected: _onReviewFilterSelected,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<String> _dayNames = [
  'จันทร์',
  'อังคาร',
  'พุธ',
  'พฤหัสบดี',
  'ศุกร์',
  'เสาร์',
  'อาทิตย์',
];

List<Widget> _buildOpenTimesRows(
  BuildContext context,
  List<OpenTime> openTimes,
) {
  final byDay = {for (final ot in openTimes) ot.dayOfWeek: ot};
  return [
    for (int day = 1; day <= 7; day++) ...[
      SizedBox(height: 4.h),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 14.r + 18.sp + 8.w),
          SizedBox(
            width: 92.w,
            child: Text(_dayNames[day - 1], style: AppText.bodyMedium(context)),
          ),
          Expanded(
            child: Text(
              _formatOpenTime(byDay[day]),
              style: AppText.bodyMedium(context).copyWith(
                color:
                    byDay[day] != null &&
                        byDay[day]!.openTime != null &&
                        byDay[day]!.closeTime != null
                    ? null
                    : AppColors.secondaryTextLight,
              ),
            ),
          ),
        ],
      ),
    ],
  ];
}

String _formatOpenTime(OpenTime? ot) {
  if (ot == null || ot.openTime == null || ot.closeTime == null) {
    return 'ปิดทำการ';
  }
  final openStr = ot.openTime!.toTimeString();
  final closeStr = ot.closeTime!.toTimeString();
  return '$openStr - $closeStr';
}

class _SectionStoreInfo extends StatelessWidget {
  const _SectionStoreInfo({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final mapHeight = screenWidth / 2.5;
    final lat = double.tryParse(store.storeLatitude);
    final lng = double.tryParse(store.storeLongitude);
    final hasLocation = lat != null && lng != null;

    final mapWidget = ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: SizedBox(
        width: double.infinity,
        height: mapHeight,
        child: IgnorePointer(
          child: hasLocation
              ? _StoreOverviewMap(
                  center: LatLng(lat, lng),
                  storeName: store.storeName,
                )
              : ColoredBox(
                  color: Colors.grey.shade200,
                  child: Center(
                    child: Icon(
                      Icons.location_off,
                      size: 40.sp,
                      color: Colors.grey,
                    ),
                  ),
                ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: hasLocation
              ? () async {
                  final googleMapsUrl = Uri.parse(
                    'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
                  );
                  final geoUrl = Uri.parse('geo:$lat,$lng');
                  try {
                    final launched = await launchUrl(
                      googleMapsUrl,
                      mode: LaunchMode.externalApplication,
                    );
                    if (!launched) throw Exception('Launch returned false');
                  } catch (_) {
                    try {
                      final launched = await launchUrl(
                        geoUrl,
                        mode: LaunchMode.externalApplication,
                      );
                      if (!launched) throw Exception('Launch returned false');
                    } catch (__) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('ไม่สามารถเปิดแผนที่ได้'),
                          ),
                        );
                      }
                    }
                  }
                }
              : null,
          child: mapWidget,
        ),
        SizedBox(height: 16.h),
        Text(
          store.storeName,
          style: AppText.h5(context).copyWith(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 12.h),
        OrderDetailStoreActionBadgeWidget(
          icon: Iconsax.call,
          label: 'โทรหาร้านค้า',
        ),
        SizedBox(height: 12.h),
        Divider(height: 1, thickness: 1, color: Colors.grey[300]),
        SizedBox(height: 12.h),
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(7.r),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.location_copy,
                color: AppColors.primary,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'ข้อมูลที่อยู่ร้าน',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            SizedBox(width: 14.r + 18.sp + 8.w),
            Expanded(
              child: Text(
                store.storeAddress,
                style: AppText.bodyMedium(context),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(7.r),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.clock_copy,
                color: AppColors.primary,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'เวลาทำการ',
              style: AppText.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        ..._buildOpenTimesRows(context, store.openTimes),
        SizedBox(height: 12.h),
      ],
    );
  }
}

class _StoreOverviewMap extends StatelessWidget {
  const _StoreOverviewMap({required this.center, required this.storeName});

  final LatLng center;
  final String storeName;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 15.0,
        minZoom: 5.0,
        maxZoom: 18.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.mobile_app',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: center,
              width: 44,
              height: 44,
              alignment: Alignment.center,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                  size: 28.sp,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReviewSummarySection extends StatelessWidget {
  const _ReviewSummarySection({required this.store});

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
                        style: AppText.h3(
                          context,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    '${store.reviewsCount} เรตติ้ง',
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(color: AppText.secondaryTextColor(context)),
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

class _ReviewFilterChips extends StatelessWidget {
  const _ReviewFilterChips({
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

class _ReviewFilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  _ReviewFilterHeaderDelegate({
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
                child: _ReviewFilterChips(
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
  bool shouldRebuild(covariant _ReviewFilterHeaderDelegate oldDelegate) {
    return oldDelegate.selectedReviewFilterIndex != selectedReviewFilterIndex ||
        oldDelegate.onReviewFilterSelected != onReviewFilterSelected ||
        oldDelegate.height != height;
  }
}

class _ReviewListSection extends StatelessWidget {
  const _ReviewListSection({required this.reviewsAsync});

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
          style: AppText.bodySmall(
            context,
          ).copyWith(color: AppText.secondaryTextColor(context)),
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
                style: AppText.bodyMedium(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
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
              style: AppText.bodySmall(
                context,
              ).copyWith(color: AppText.secondaryTextColor(context)),
            ),
          ],
        ),
        if (comment != null && comment.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Text(
            comment,
            style: AppText.bodySmall(
              context,
            ).copyWith(color: Colors.grey[800], fontSize: 13.sp),
          ),
        ],
      ],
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
          style: AppText.bodySmall(
            context,
          ).copyWith(color: AppText.secondaryTextColor(context)),
        ),
      ],
    ),
  );
}
