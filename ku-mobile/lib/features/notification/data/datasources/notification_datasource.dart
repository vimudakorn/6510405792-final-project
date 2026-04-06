import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/notification/data/models/response/notification_item_response.dart';

abstract class NotificationDatasource {
  Future<ResponsePaging<NotificationItemResponse>> getNotifications({
    required String role,
    required int offset,
    required int size,
  });

  Future<ResponseVo<void>> markAllRead({required String role});

  Future<ResponseVo<void>> markRead({required int notificationId});
}
