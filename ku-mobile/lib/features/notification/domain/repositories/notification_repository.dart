import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/notification/domain/entities/notification_list_page_result.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';

abstract class NotificationRepository {
  Future<Result<NotificationListPageResult>> getNotificationsPage({
    required NotificationRole role,
    required int pageIndex,
    required int pageSize,
  });

  Future<Result<void>> markAllRead({required NotificationRole role});

  Future<Result<void>> markRead({required int notificationId});
}
