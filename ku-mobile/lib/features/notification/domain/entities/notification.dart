import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification.freezed.dart';

/// Notification entity representing a notification item
@freezed
class NotificationEntity with _$NotificationEntity {
  const factory NotificationEntity({
    required int notificationId,
    required String title,
    required String message,
    String? type,
    required int shrEmployeeId,
    int? ref,
    required bool read,
    String? imageUrl,
    DateTime? timestamp,
  }) = _NotificationEntity;

  const NotificationEntity._();
}
