import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/app_circle_avatar.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/entities/behavior_score_deduction_item.dart';
import 'package:mobile_app/features/admin/presentation/controllers/admin_behavior_deductions_controller.dart';
import 'package:mobile_app/features/admin/presentation/routes/admin_behavior_deductions_route_args.dart';
import 'package:mobile_app/features/admin/presentation/state/admin_behavior_deductions_list_state.dart';

class AdminBehaviorDeductionsPage extends ConsumerStatefulWidget {
  const AdminBehaviorDeductionsPage({super.key, required this.args});

  final AdminBehaviorDeductionsRouteArgs args;

  @override
  ConsumerState<AdminBehaviorDeductionsPage> createState() =>
      _AdminBehaviorDeductionsPageState();
}

class _AdminBehaviorDeductionsPageState
    extends ConsumerState<AdminBehaviorDeductionsPage> {
  static const double _loadMoreThreshold = 200;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(
            adminBehaviorDeductionsControllerProvider(widget.args).notifier,
          )
          .fetchFirstPage();
    });
  }

  String _formatCreatedAt(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    return DateFormat('dd/MM/yyyy HH:mm').format(local);
  }

  Widget _buildStatusChip({
    required String text,
    required Color color,
    required BuildContext context,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        text,
        style: AppText.bodySmall(
          context,
        ).copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildSubjectDetail(BuildContext context, AdminDirectoryItem item) {
    final subtitleColor = AppText.secondaryTextColor(context);
    final hasMetadata = item.metadata != null && item.metadata!.isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCircleAvatar(
            displayName: item.displayName,
            imageUrl: item.avatarUrl,
            radius: 32.r,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.displayName,
                  style: AppText.h5(context).copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.sp,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  item.secondaryText,
                  style: AppText.bodyMedium(
                    context,
                  ).copyWith(color: subtitleColor, height: 1.3),
                ),
                if (hasMetadata) ...[
                  SizedBox(height: 8.h),
                  Text(
                    item.metadata!,
                    style: AppText.bodySmall(
                      context,
                    ).copyWith(color: subtitleColor, height: 1.25),
                  ),
                ],
                SizedBox(height: 12.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    _buildStatusChip(
                      text: item.type.label,
                      color: AppColors.primary,
                      context: context,
                    ),
                    if (item.isActive != null)
                      _buildStatusChip(
                        text: item.isActive! ? 'ใช้งาน' : 'ปิดใช้งาน',
                        color: item.isActive! ? Colors.green : Colors.grey,
                        context: context,
                      ),
                    if (item.isVerified != null)
                      _buildStatusChip(
                        text: item.isVerified! ? 'ยืนยันแล้ว' : 'ยังไม่ยืนยัน',
                        color: item.isVerified! ? Colors.green : Colors.orange,
                        context: context,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeductionsSectionHeader(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor.withValues(alpha: 0.2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, thickness: 1, color: dividerColor),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
          child: Text(
            'ประวัติการหักคะแนนพฤติกรรม',
            style: AppText.bodyLarge(context).copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16.sp,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeductionRow(
    BuildContext context,
    BehaviorScoreDeductionItem item,
  ) {
    final subtitleColor = AppText.secondaryTextColor(context);
    final deltaColor = item.scoreDelta < 0 ? Colors.redAccent : Colors.green;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.eventTitle,
                  style: AppText.bodyLarge(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600, fontSize: 15.sp),
                ),
              ),
              Text(
                item.scoreDelta > 0
                    ? '+${item.scoreDelta}'
                    : '${item.scoreDelta}',
                style: AppText.bodyLarge(context).copyWith(
                  color: deltaColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 15.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            item.eventDescription,
            style: AppText.bodySmall(
              context,
            ).copyWith(color: subtitleColor, height: 1.25),
          ),
          if (item.comment != null && item.comment!.trim().isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              'หมายเหตุ: ${item.comment}',
              style: AppText.bodySmall(context).copyWith(
                color: subtitleColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          SizedBox(height: 6.h),
          Text(
            _formatCreatedAt(item.createdAt),
            style: AppText.bodySmall(context).copyWith(color: subtitleColor),
          ),
        ],
      ),
    );
  }

  List<Widget> _deductionSliversForState(
    BuildContext context,
    AsyncValue<AdminBehaviorDeductionsListState> listState,
  ) {
    return listState.when(
      loading: () => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32.h),
              child: const CircularProgressIndicator(),
            ),
          ),
        ),
      ],
      error: (error, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 48.sp, color: Colors.redAccent),
                SizedBox(height: 12.h),
                Text(
                  'เกิดข้อผิดพลาดในการโหลดข้อมูล',
                  style: AppText.bodyMedium(context),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  '$error',
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall(
                    context,
                  ).copyWith(color: AppText.secondaryTextColor(context)),
                ),
                SizedBox(height: 14.h),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(
                          adminBehaviorDeductionsControllerProvider(
                            widget.args,
                          ).notifier,
                        )
                        .fetchFirstPage();
                  },
                  child: const Text('ลองอีกครั้ง'),
                ),
              ],
            ),
          ),
        ),
      ],
      data: (state) {
        if (state.items.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                child: Text(
                  'ไม่มีประวัติการหักคะแนน',
                  style: AppText.bodyMedium(context),
                ),
              ),
            ),
          ];
        }

        final count =
            state.items.length +
            (state.hasMore || state.isLoadingMore ? 1 : 0);

        return [
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= state.items.length) {
                  return state.isLoadingMore
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : const SizedBox.shrink();
                }
                final isLastItem = index == state.items.length - 1;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDeductionRow(context, state.items[index]),
                    if (!isLastItem)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 16.w,
                        endIndent: 16.w,
                        color: Theme.of(
                          context,
                        ).dividerColor.withValues(alpha: 0.18),
                      ),
                  ],
                );
              },
              childCount: count,
            ),
          ),
        ];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.args.subject;
    final listState = ref.watch(
      adminBehaviorDeductionsControllerProvider(widget.args),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          subject.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          final metrics = notification.metrics;
          if (metrics.pixels >=
              metrics.maxScrollExtent - _loadMoreThreshold) {
            ref
                .read(
                  adminBehaviorDeductionsControllerProvider(
                    widget.args,
                  ).notifier,
                )
                .loadMore();
          }
          return false;
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildSubjectDetail(context, subject),
            ),
            SliverToBoxAdapter(
              child: _buildDeductionsSectionHeader(context),
            ),
            ..._deductionSliversForState(context, listState),
            SliverToBoxAdapter(child: SizedBox(height: 16.h)),
          ],
        ),
      ),
    );
  }
}
