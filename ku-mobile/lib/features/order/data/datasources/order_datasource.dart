import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/order/data/models/request/order_create_request.dart';
import 'package:mobile_app/features/order/data/models/request/order_status_update_request.dart';
import 'package:mobile_app/features/order/data/models/response/order_cancel_behavior_option_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_response.dart';

abstract class OrderDatasource {
  /// Create a new order
  Future<ResponseVo<OrderHistoryDetailResponse>> createOrder({
    required OrderCreateRequest request,
  });

  /// Update order status
  Future<ResponseVo<void>> updateOrderStatus({
    required OrderStatusUpdateRequest request,
  });

  /// Cancel-reason options for store or rider (`type` query).
  Future<ResponseList<OrderCancelBehaviorOptionResponse>>
  getCancelBehaviorOptions({
    required int orderId,
    required String type,
  });

  /// Get order history with pagination
  Future<ResponsePaging<OrderHistoryResponse>> findOrderHistoryPagination({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    bool includeDetail = false,
    String? type,
  });

  /// Get order detail by order ID
  Future<ResponseVo<OrderHistoryDetailResponse>> findOrderDetail({
    required int orderId,
    String? type,
  });

  /// Update rider location for order tracking
  Future<ResponseVo<void>> updateRiderLocation({
    required String orderId,
    required double latitude,
    required double longitude,
  });
}
