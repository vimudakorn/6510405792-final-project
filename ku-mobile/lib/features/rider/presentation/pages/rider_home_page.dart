import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/providers/order_provider.dart';
import 'package:mobile_app/core/utils/currency_utils.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/rider/presentation/widgets/rider_home_order_card_widget.dart';

import '../../../../core/providers/rider_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

class RiderHomePage extends ConsumerStatefulWidget {
  const RiderHomePage({super.key});

  @override
  ConsumerState<RiderHomePage> createState() => _RiderHomePageState();
}

class _RiderHomePageState extends ConsumerState<RiderHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref
          .read(getRiderDetailControllerProvider.notifier)
          .loadRiderDetail();

      if (!mounted) return;
      _refetchOrderHistoryForRiderHome();
    });
  }

  /// Loads order history for rider home (completed/canceled). Call when page
  /// becomes visible again e.g. after returning from rider order finding.
  Future<void> _refetchOrderHistoryForRiderHome() async {
    if (!mounted) return;
    final data = ref.read(getRiderDetailControllerProvider).valueOrNull;
    if (data?.riderId == null) return;
    debugPrint('riderId: ${data?.riderId}');
    await ref
        .read(orderControllerProvider.notifier)
        .findOrderHistoryPagination(
          page: 1,
          pageSize: 5,
          search:
              'rider_id=${data!.riderId},status=${OrderStatus.completed.value}|status=${OrderStatus.canceled.value}',
          sortField: 'created_at',
          sortType: 'desc',
          type: 'rider',
        );
  }

  @override
  Widget build(BuildContext context) {
    final riderState = ref.watch(getRiderDetailControllerProvider);
    final rider = riderState.valueOrNull;
    final orderState = ref.watch(orderControllerProvider);
    final canReceiveJobs =
        rider != null && rider.isVerify && (rider.behaviorScore ?? 0) >= 50;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              16.w,
              MediaQuery.of(context).padding.top + 8.h,
              16.w,
              120.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28.r,
                        backgroundColor: Colors.grey[300],
                        backgroundImage: () {
                          final url = resolveMediaUrl(rider?.profileImageUrl);
                          return url != null && url.isNotEmpty
                              ? NetworkImage(url)
                              : null;
                        }(),
                        child: () {
                          final url = resolveMediaUrl(rider?.profileImageUrl);
                          return url == null || url.isEmpty
                              ? Icon(
                                  Icons.person,
                                  size: 36.sp,
                                  color: Colors.grey,
                                )
                              : null;
                        }(),
                      ),
                      SizedBox(width: 14.w),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'สวัสดี!',
                            style: AppText.bodyMedium(context).copyWith(
                              fontSize: 15.sp,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            rider != null
                                ? '${rider.firstName} ${rider.lastName}'
                                : '...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyLarge(context).copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(color: Colors.grey[300], thickness: 1.5, height: 1.5),
                SizedBox(height: 16.h),
                Text(
                  "สถานะของคุณ",
                  style: AppText.bodyMedium(context).copyWith(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/piggy-bank-icon.svg',
                      width: 38.w,
                      height: 38.h,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).primaryColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "รายได้วันนี้",
                          style: AppText.bodyMedium(context).copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          rider == null
                              ? '—'
                              : formatCurrency(
                                  rider.todayEarnings ?? 0,
                                  reverse: true,
                                ),
                          style: AppText.bodyLarge(context).copyWith(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "อีก 5 งานเพื่อรับ โบนัส 500 บาท!",
                          style: AppText.bodySmall(context).copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 22.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/behavior-score-icon.svg',
                      width: 38.w,
                      height: 38.h,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).primaryColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'คะแนนพฤติกรรม',
                            style: AppText.bodyMedium(context).copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                rider == null || rider.behaviorScore == null
                                    ? '—'
                                    : '${rider.behaviorScore}',
                                style: AppText.bodyLarge(context).copyWith(
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              if (rider != null &&
                                  rider.behaviorScore != null) ...[
                                Text(
                                  ' /100',
                                  style: AppText.bodyLarge(context).copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 22.h),
                Divider(color: Colors.grey[300], thickness: 1.5, height: 1.5),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "ประวัติการรับงาน",
                      style: AppText.bodyMedium(context).copyWith(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(10.w, 0),
                      child: TextButton(
                        onPressed: () {
                          context.go('/page/rider/history');
                        },
                        child: Row(
                          children: [
                            Text(
                              "ดูทั้งหมด",
                              style: AppText.bodyMedium(context).copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_outlined,
                              size: 16.sp,
                              color: Theme.of(context).primaryColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                orderState.when(
                  data: (state) {
                    final orders = state.orders;
                    if (orders.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 32.h),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.shopping_bag_outlined,
                                size: 48.sp,
                                color: AppText.secondaryTextColor(context),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                'ยังไม่มีประวัติการรับงาน',
                                style: AppText.bodyMedium(context).copyWith(
                                  color: AppText.secondaryTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: orders
                          .take(5)
                          .map(
                            (order) => RiderHomeOrderCardWidget(order: order),
                          )
                          .toList(),
                    );
                  },
                  loading: () => Column(
                    children: List.generate(
                      3,
                      (_) => const RiderHomeOrderCardWidget(order: null),
                    ),
                  ),
                  error: (error, stackTrace) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 32.h),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48.sp,
                            color: AppText.secondaryTextColor(context),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'เกิดข้อผิดพลาดในการโหลดข้อมูล',
                            style: AppText.bodyMedium(context).copyWith(
                              color: AppText.secondaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 1,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: canReceiveJobs
                      ? () async {
                          await context.push('/order/rider/finding');
                          if (!mounted) return;
                          await _refetchOrderHistoryForRiderHome();
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: Colors.grey[400],
                    disabledForegroundColor: Colors.grey[200],
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 12.h,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'พร้อมรับงาน',
                    style: AppText.button(
                      canReceiveJobs ? AppColors.white : Colors.grey[200]!,
                    ).copyWith(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
