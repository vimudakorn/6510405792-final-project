import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/notification/data/models/response/notification_count_response.dart';

part 'overall_notification_response.freezed.dart';

/// Overall notification response model used for both HTTP API and Socket events
@freezed
class OverallNotificationResponse with _$OverallNotificationResponse {
  const factory OverallNotificationResponse({
    required List<NotificationCountResponse> counts,
    required int total,
  }) = _OverallNotificationResponse;

  const OverallNotificationResponse._();

  factory OverallNotificationResponse.fromJson(Map<String, dynamic> json) {
    return OverallNotificationResponse(
      counts: (json['counts'] as List<dynamic>?)
              ?.map(
                (item) => NotificationCountResponse.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
    );
  }
}
