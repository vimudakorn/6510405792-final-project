import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/providers/notification_count_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_text.dart';
import 'package:mobile_app/core/utils/media_url_resolver.dart';
import 'package:mobile_app/features/notification/domain/entities/notification.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';
import 'package:mobile_app/features/notification/presentation/controllers/notification_list_controller.dart';
import 'package:mobile_app/features/notification/presentation/state/notification_list_state.dart';
import 'package:mobile_app/features/notification/presentation/utils/notification_type_visuals.dart';

class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key, required this.role});

  final NotificationRole role;

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> {
  late final ScrollController _scrollController;
  bool _markAllBusy = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent <= 0) return;
    if (pos.pixels < pos.maxScrollExtent - 280) return;
    ref
        .read(notificationListControllerProvider(widget.role).notifier)
        .loadMore();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(
      notificationListControllerProvider(widget.role),
    );
    final notifications = listState.items;
    final socketUnreadCount = ref.watch(notificationCountNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'การแจ้งเตือน ($socketUnreadCount)',
            style: AppText.h5(context).copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        actions: [
          if (socketUnreadCount > 0)
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: TextButton(
                onPressed: _markAllBusy
                    ? null
                    : () async {
                        setState(() => _markAllBusy = true);
                        try {
                          await ref
                              .read(
                                notificationListControllerProvider(
                                  widget.role,
                                ).notifier,
                              )
                              .markAllRead();
                        } finally {
                          if (mounted) {
                            setState(() => _markAllBusy = false);
                          }
                        }
                      },
                child: Text(
                  'อ่านทั้งหมด',
                  style: AppText.labelLarge(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref
            .read(notificationListControllerProvider(widget.role).notifier)
            .refresh(),
        child: _buildBody(context, listState, notifications),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NotificationListUiState listState,
    List<NotificationEntity> notifications,
  ) {
    if (listState.isLoading &&
        notifications.isEmpty &&
        listState.errorMessage == null) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [SliverFillRemaining(child: _buildLoadingState(context))],
      );
    }

    if (listState.errorMessage != null && notifications.isEmpty) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: _buildErrorState(context, listState.errorMessage!),
          ),
        ],
      );
    }

    if (!listState.isLoading &&
        notifications.isEmpty &&
        listState.errorMessage == null) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [SliverFillRemaining(child: _buildEmptyState(context))],
      );
    }

    final showFooter = listState.isLoadingMore && listState.hasMore;
    final dividerColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.borderDark
        : AppColors.borderLight;

    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final count = notifications.length;
            if (index < count) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _NotificationCard(
                    notification: notifications[index],
                    onUnreadTap: notifications[index].read
                        ? null
                        : () => ref
                              .read(
                                notificationListControllerProvider(
                                  widget.role,
                                ).notifier,
                              )
                              .markNotificationRead(
                                notifications[index].notificationId,
                              ),
                  ),
                  if (index < count - 1 || showFooter)
                    Divider(height: 1, thickness: 1, color: dividerColor),
                ],
              );
            }
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Center(
                child: SizedBox(
                  width: 24.w,
                  height: 24.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            );
          }, childCount: notifications.length + (showFooter ? 1 : 0)),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.warning_2,
              size: 48.sp,
              color: AppText.secondaryTextColor(context),
            ),
            SizedBox(height: 16.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium(
                context,
              ).copyWith(color: AppText.secondaryTextColor(context)),
            ),
            SizedBox(height: 20.h),
            FilledButton(
              onPressed: () => ref
                  .read(
                    notificationListControllerProvider(widget.role).notifier,
                  )
                  .loadFirstPage(),
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16.h),
          Text(
            'กำลังโหลด...',
            style: AppText.bodyMedium(
              context,
            ).copyWith(color: AppText.secondaryTextColor(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.notification,
            size: 64.sp,
            color: AppText.secondaryTextColor(context),
          ),
          SizedBox(height: 16.h),
          Text(
            'ไม่มีการแจ้งเตือน',
            style: AppText.h6(
              context,
            ).copyWith(color: AppText.secondaryTextColor(context)),
          ),
          SizedBox(height: 8.h),
          Text(
            'การแจ้งเตือนจะแสดงที่นี่',
            style: AppText.bodySmall(
              context,
            ).copyWith(color: AppText.secondaryTextColor(context)),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationEntity notification;
  final VoidCallback? onUnreadTap;

  const _NotificationCard({required this.notification, this.onUnreadTap});

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.read;
    final imageUrl = resolveMediaUrl(notification.imageUrl);
    final typeAccent = NotificationTypeVisuals.accentFor(notification.type);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onUnreadTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                NotificationTypeVisuals.iconFor(notification.type),
                color: typeAccent,
                size: 24.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: AppText.h6(context).copyWith(
                              fontWeight: isUnread
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: AppText.primaryTextColor(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8.w,
                            height: 8.h,
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      notification.message,
                      style: AppText.bodyMedium(
                        context,
                      ).copyWith(color: AppText.secondaryTextColor(context)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8.h),
                    if (notification.timestamp != null)
                      Row(
                        children: [
                          Icon(
                            Iconsax.clock,
                            size: 12.sp,
                            color: AppText.secondaryTextColor(context),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            _formatTimestamp(notification.timestamp!),
                            style: AppText.bodySmall(context).copyWith(
                              color: AppText.secondaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (imageUrl != null) ...[
                SizedBox(width: 12.w),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.network(
                    imageUrl,
                    width: 56.w,
                    height: 56.h,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 56.w,
                        height: 56.h,
                        color: AppColors.borderLight,
                        child: Icon(
                          Iconsax.image,
                          size: 24.sp,
                          color: AppText.secondaryTextColor(context),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 7) {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} วันที่แล้ว';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ชั่วโมงที่แล้ว';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} นาทีที่แล้ว';
    } else {
      return 'เมื่อสักครู่';
    }
  }
}
