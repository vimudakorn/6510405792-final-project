import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/order/data/datasources/order_datasource.dart';
import 'package:mobile_app/features/order/data/models/request/order_create_request.dart';
import 'package:mobile_app/features/order/data/models/request/order_status_update_request.dart';
import 'package:mobile_app/features/order/data/models/response/order_cancel_behavior_option_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_response.dart';

class OrderRemoteDatasource implements OrderDatasource {
  final DioClient _dioClient;

  OrderRemoteDatasource({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<ResponseVo<OrderHistoryDetailResponse>> createOrder({
    required OrderCreateRequest request,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.orderCreate(request.cartId.toString()),
      data: request.toJson(),
    );

    return ApiResponseFactory.createResponseVo<OrderHistoryDetailResponse>(
      response.data as Map<String, dynamic>,
      (json) => OrderHistoryDetailResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<void>> updateOrderStatus({
    required OrderStatusUpdateRequest request,
  }) async {
    final response = await _dioClient.patch(
      ApiConstants.orderUpdateStatus(request.orderId.toString()),
      data: request.toJson(),
    );

    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (json) {},
    );
  }

  @override
  Future<ResponseList<OrderCancelBehaviorOptionResponse>>
  getCancelBehaviorOptions({
    required int orderId,
    required String type,
  }) async {
    final response = await _dioClient.get(
      ApiConstants.orderCancelBehaviorOptions(orderId.toString()),
      queryParameters: {'type': type},
    );
    return ApiResponseFactory.createResponseList<OrderCancelBehaviorOptionResponse>(
      response.data as Map<String, dynamic>,
      OrderCancelBehaviorOptionResponse.fromJson,
    );
  }

  @override
  Future<ResponsePaging<OrderHistoryResponse>> findOrderHistoryPagination({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    bool includeDetail = false,
    String? type,
  }) async {
    final queryParams = <String, dynamic>{
      'offset': page - 1, // Convert page (1-based) to offset (0-based)
      'size': pageSize,
      'q': search,
      'sort_by': sortField,
      'sort_type': sortType,
    };
    if (type != null) {
      queryParams['type'] = type;
    }
    if (includeDetail) {
      queryParams['include_detail'] = true;
    }
    final response = await _dioClient.get(
      ApiConstants.orderHistory,
      queryParameters: queryParams,
    );
    return ApiResponseFactory.createResponsePaging<OrderHistoryResponse>(
      response.data as Map<String, dynamic>,
      (json) => OrderHistoryResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<OrderHistoryDetailResponse>> findOrderDetail({
    required int orderId,
    String? type,
  }) async {
    final queryParams = <String, dynamic>{};
    if (type != null) {
      queryParams['type'] = type;
    }
    final response = await _dioClient.get(
      ApiConstants.order(orderId.toString()),
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    return ApiResponseFactory.createResponseVo<OrderHistoryDetailResponse>(
      response.data as Map<String, dynamic>,
      (json) => OrderHistoryDetailResponse.fromJson(json),
    );
  }

  @override
  Future<ResponseVo<void>> updateRiderLocation({
    required String orderId,
    required double latitude,
    required double longitude,
  }) async {
    final body = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
    };
    final response = await _dioClient.patch(
      ApiConstants.orderRiderLocation(orderId),
      data: body,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (_) {},
    );
  }
}
