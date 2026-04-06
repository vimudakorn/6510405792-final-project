import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/notification/domain/entities/notification.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';

part 'notification_item_response.freezed.dart';

/// Notification item response model used for both HTTP API and Socket events
@freezed
class NotificationItemResponse with _$NotificationItemResponse {
  const factory NotificationItemResponse({
    required int notificationId,
    required String title,
    required String message,
    String? type,
    String? role,
    required int shrEmployeeId,
    int? ref,
    required bool read,
    String? imageUrl,
    String? timestamp,
  }) = _NotificationItemResponse;

  const NotificationItemResponse._();

  factory NotificationItemResponse.fromJson(Map<String, dynamic> json) {
    final nid = json['notification_id'];
    final notificationId = nid is int
        ? nid
        : nid is num
        ? nid.toInt()
        : int.parse(nid.toString());

    final shrRaw = json['shr_employee_id'];
    final shrEmployeeId = shrRaw == null
        ? 0
        : shrRaw is int
        ? shrRaw
        : (shrRaw as num).toInt();

    final message =
        json['message'] as String? ?? json['body'] as String? ?? '';

    return NotificationItemResponse(
      notificationId: notificationId,
      title: json['title'] as String,
      message: message,
      type: json['type'] as String?,
      role: json['role'] as String?,
      shrEmployeeId: shrEmployeeId,
      ref: json['ref'] as int?,
      read: json['read'] as bool? ?? json['is_read'] as bool? ?? false,
      imageUrl: json['image_url'] as String?,
      timestamp:
          json['timestamp'] as String? ?? json['created_at'] as String?,
    );
  }

  NotificationEntity toEntity() {
    return NotificationEntity(
      notificationId: notificationId,
      title: title,
      message: message,
      type: type,
      shrEmployeeId: shrEmployeeId,
      ref: ref,
      read: read,
      imageUrl: imageUrl,
      timestamp: timestamp != null ? DateTimeUtils.parseUtc(timestamp!) : null,
    );
  }
}
