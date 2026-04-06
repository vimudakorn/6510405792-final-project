import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/widget/app_circle_avatar.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';
import 'package:mobile_app/features/admin/presentation/controllers/admin_user_list_controller.dart';
import 'package:mobile_app/features/admin/presentation/routes/admin_behavior_deductions_route_args.dart';

class AdminUserPage extends ConsumerStatefulWidget {
  const AdminUserPage({super.key});

  @override
  ConsumerState<AdminUserPage> createState() => _AdminUserPageState();
}

class _AdminUserPageState extends ConsumerState<AdminUserPage> {
  static const double _loadMoreThreshold = 200;

  AdminDirectoryType _selectedType = AdminDirectoryType.user;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(adminUserListControllerProvider.notifier)
          .fetchFirstPage(type: _selectedType);
    });
  }

  Future<void> _onTypeChanged(AdminDirectoryType type) async {
    if (_selectedType == type) return;
    setState(() => _selectedType = type);
    await ref
        .read(adminUserListControllerProvider.notifier)
        .fetchFirstPage(type: type);
  }

  void _onDirectoryItemTap(BuildContext context, AdminDirectoryItem item) {
    final q = AdminBehaviorDeductionsRouteArgs.qForItem(item);
    if (q != null) {
      context.push(
        '/admin/behavior-deductions',
        extra: AdminBehaviorDeductionsRouteArgs(q: q, subject: item),
      );
      return;
    }
    final String message;
    if (item.type == AdminDirectoryType.admin) {
      message = 'ไม่รองรับการดูคะแนนพฤติกรรมสำหรับแอดมิน';
    } else if (item.type == AdminDirectoryType.user) {
      message = 'ไม่พบรหัสโปรไฟล์สำหรับผู้ใช้นี้';
    } else {
      message = 'ไม่สามารถเปิดรายการหักคะแนนได้';
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildTypeSegmentBar(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 1.h),
      child: Row(
        children: AdminDirectoryType.values.map((type) {
          final isActive = _selectedType == type;
          final color = isActive
              ? AppColors.primary
              : AppText.secondaryTextColor(context);
          return Expanded(
            child: GestureDetector(
              onTap: () => _onTypeChanged(type),
              behavior: HitTestBehavior.translucent,
              child: Container(
                padding: EdgeInsets.fromLTRB(2.w, 0.h, 2.w, 8.h),
                decoration: isActive
                    ? BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: color, width: 2),
                        ),
                      )
                    : null,
                alignment: Alignment.center,
                child: Text(
                  type.label,
                  style: AppText.bodyLarge(context).copyWith(
                    fontSize: 16.sp,
                    color: color,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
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

  Widget _buildListItem(BuildContext context, AdminDirectoryItem item) {
    final subtitleColor = AppText.secondaryTextColor(context);
    final hasMetadata = item.metadata != null && item.metadata!.isNotEmpty;

    return InkWell(
      onTap: () => _onDirectoryItemTap(context, item),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCircleAvatar(
              displayName: item.displayName,
              imageUrl: item.avatarUrl,
              radius: 21.r,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayName,
                    style: AppText.bodyLarge(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600, fontSize: 15.sp),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    item.secondaryText,
                    style: AppText.bodyMedium(
                      context,
                    ).copyWith(color: subtitleColor, height: 1.25),
                  ),
                  if (hasMetadata) ...[
                    SizedBox(height: 4.h),
                    Text(
                      item.metadata!,
                      style: AppText.bodySmall(
                        context,
                      ).copyWith(color: subtitleColor, height: 1.2),
                    ),
                  ],
                  SizedBox(height: 10.h),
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
                          text: item.isVerified!
                              ? 'ยืนยันแล้ว'
                              : 'ยังไม่ยืนยัน',
                          color: item.isVerified!
                              ? Colors.green
                              : Colors.orange,
                          context: context,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final listState = ref.watch(adminUserListControllerProvider);
    return listState.when(
      data: (state) {
        if (state.items.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(32.h),
              child: Text(
                'ไม่พบข้อมูล${_selectedType.label}',
                style: AppText.bodyMedium(context),
              ),
            ),
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            final metrics = notification.metrics;
            if (metrics.pixels >=
                metrics.maxScrollExtent - _loadMoreThreshold) {
              ref.read(adminUserListControllerProvider.notifier).loadMore();
            }
            return false;
          },
          child: ListView.builder(
            key: ValueKey<AdminDirectoryType>(_selectedType),
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.only(top: 2.h, bottom: 16.h),
            itemCount:
                state.items.length +
                (state.hasMore || state.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == state.items.length) {
                return state.isLoadingMore
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : const SizedBox.shrink();
              }
              final isLastItem = index == state.items.length - 1;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildListItem(context, state.items[index]),
                  if (!isLastItem)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.18),
                    ),
                ],
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48.sp, color: Colors.redAccent),
              SizedBox(height: 12.h),
              Text(
                'เกิดข้อผิดพลาดในการโหลดข้อมูล',
                style: AppText.bodyMedium(context),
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
                      .read(adminUserListControllerProvider.notifier)
                      .fetchFirstPage(type: _selectedType);
                },
                child: const Text('ลองอีกครั้ง'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'ผู้ใช้งาน',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildTypeSegmentBar(context),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }
}
