import 'package:mobile_app/features/notification/domain/entities/notification.dart';

class NotificationListPageResult {
  const NotificationListPageResult({
    required this.items,
    required this.hasMore,
  });

  final List<NotificationEntity> items;
  final bool hasMore;
}
