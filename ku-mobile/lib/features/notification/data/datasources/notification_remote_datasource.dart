import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/notification/data/datasources/notification_datasource.dart';
import 'package:mobile_app/features/notification/data/models/response/notification_item_response.dart';

class NotificationRemoteDatasource implements NotificationDatasource {
  final DioClient _dioClient;

  NotificationRemoteDatasource({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<ResponsePaging<NotificationItemResponse>> getNotifications({
    required String role,
    required int offset,
    required int size,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.notificationList,
      queryParameters: {
        'role': role,
        'offset': offset,
        'size': size,
      },
    );
    return ApiResponseFactory.createResponsePaging<NotificationItemResponse>(
      response.data as Map<String, dynamic>,
      NotificationItemResponse.fromJson,
    );
  }

  @override
  Future<ResponseVo<void>> markAllRead({required String role}) async {
    final response = await _dioClient.post(
      ApiConstants.notificationsMarkAllRead,
      queryParameters: {'role': role},
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (_) {},
    );
  }

  @override
  Future<ResponseVo<void>> markRead({required int notificationId}) async {
    final response = await _dioClient.post(
      ApiConstants.notificationsMarkRead(notificationId),
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (_) {},
    );
  }
}
