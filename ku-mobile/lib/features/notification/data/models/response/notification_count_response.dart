import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_count_response.freezed.dart';

/// Notification count response model used for both HTTP API and Socket events
@freezed
class NotificationCountResponse with _$NotificationCountResponse {
  const factory NotificationCountResponse({
    required String role,
    required int count,
  }) = _NotificationCountResponse;

  const NotificationCountResponse._();

  factory NotificationCountResponse.fromJson(Map<String, dynamic> json) {
    return NotificationCountResponse(
      role: json['role'] as String,
      count: json['count'] as int,
    );
  }
}
