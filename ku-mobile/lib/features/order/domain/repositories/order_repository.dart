import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/entities/order_cancel_behavior_option.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

abstract class OrderRepository {
  /// Create a new order
  Future<Result<Order>> createOrder({required int cartId});

  /// Update order status
  Future<Result<void>> updateOrderStatus({
    required int orderId,
    required OrderStatus status,
    String? behaviorEventCode,
    String? comment,
    String? cancelType,
  });

  /// Reasons for cancelling as store or rider (GET .../cancel/behavior/options).
  Future<Result<List<OrderCancelBehaviorOption>>> getCancelBehaviorOptions({
    required int orderId,
    required OrderCancelActorType actorType,
  });

  /// Get order history with pagination
  Future<Result<PagedResult<Order>>> findOrderHistoryPagination({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    bool includeDetail = false,
    String? type,
  });

  /// Get order detail by order ID
  Future<Result<Order>> findOrderDetail({required int orderId, String? type});

  /// Update rider location for order tracking
  Future<Result<void>> updateRiderLocation({
    required String orderId,
    required double latitude,
    required double longitude,
  });
}
