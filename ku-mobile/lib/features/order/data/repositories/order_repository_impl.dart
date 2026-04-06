import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/order/data/datasources/order_datasource.dart';
import 'package:mobile_app/features/order/data/models/request/order_create_request.dart';
import 'package:mobile_app/features/order/data/models/request/order_status_update_request.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/entities/order_cancel_behavior_option.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Implementation of OrderRepository
class OrderRepositoryImpl implements OrderRepository {
  final OrderDatasource _remoteDataSource;

  OrderRepositoryImpl({required OrderDatasource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<Order>> createOrder({required int cartId}) async {
    try {
      final request = OrderCreateRequest(cartId: cartId);

      final response = await _remoteDataSource.createOrder(request: request);
      if (response.isSuccess && response.data != null) {
        // Convert OrderHistoryDetailResponse to Order entity
        return Result.success(response.data!.toEntity());
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to create order',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to create order: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> updateOrderStatus({
    required int orderId,
    required OrderStatus status,
    String? behaviorEventCode,
    String? comment,
    String? cancelType,
  }) async {
    try {
      final request = OrderStatusUpdateRequest(
        orderId: orderId,
        status: status,
        behaviorEventCode: behaviorEventCode,
        comment: comment,
        cancelType: cancelType,
      );

      final response = await _remoteDataSource.updateOrderStatus(
        request: request,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update order status',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update order status: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<List<OrderCancelBehaviorOption>>> getCancelBehaviorOptions({
    required int orderId,
    required OrderCancelActorType actorType,
  }) async {
    try {
      final response = await _remoteDataSource.getCancelBehaviorOptions(
        orderId: orderId,
        type: actorType.apiValue,
      );
      if (response.isSuccess && response.data != null) {
        return Result.success(
          response.data!.map((e) => e.toEntity()).toList(),
        );
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load cancel options',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to load cancel options: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<PagedResult<Order>>> findOrderHistoryPagination({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    bool includeDetail = false,
    String? type,
  }) async {
    try {
      final response = await _remoteDataSource.findOrderHistoryPagination(
        page: page,
        pageSize: pageSize,
        search: search,
        sortField: sortField,
        sortType: sortType,
        includeDetail: includeDetail,
        type: type,
      );
      if (response.isSuccess && response.data != null) {
        final orders = response.data!.map((e) => e.toEntity()).toList();
        final pageSizeFromResponse = response.pageSize > 0
            ? response.pageSize
            : pageSize;
        return Result.success(
          PagedResult(
            items: orders,
            pageSize: pageSizeFromResponse,
            page: response.currentPage,
            hasNextPage: response.hasMorePages,
          ),
        );
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to find order history',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to find order history: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<Order>> findOrderDetail({
    required int orderId,
    String? type,
  }) async {
    try {
      final response = await _remoteDataSource.findOrderDetail(
        orderId: orderId,
        type: type,
      );
      if (response.isSuccess && response.data != null) {
        return Result.success(response.data!.toEntity());
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to find order detail',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to find order detail: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> updateRiderLocation({
    required String orderId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _remoteDataSource.updateRiderLocation(
        orderId: orderId,
        latitude: latitude,
        longitude: longitude,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update rider location',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update rider location: ${e.toString()}',
        ),
      );
    }
  }
}
