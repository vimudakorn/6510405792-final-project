import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/domain/usecases/create_order_usecase.dart';
import 'package:mobile_app/features/order/domain/usecases/find_order_detail_usecase.dart';
import 'package:mobile_app/features/order/domain/usecases/find_order_history_pagination_usecase.dart';
import 'package:mobile_app/features/order/domain/usecases/update_order_status_usecase.dart';
import 'package:mobile_app/features/order/presentation/state/order_page_list_state.dart';
import 'package:mobile_app/features/order/presentation/utils/order_list_search_status_filter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'order_controller.g.dart';

@Riverpod(keepAlive: true)
class OrderController extends _$OrderController {
  @override
  AsyncValue<OrderPageListState> build() {
    return const AsyncValue.data(OrderPageListState());
  }

  Future<void> findOrderHistoryPagination({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    bool? includeDetail = false,
    String? type,
  }) async {
    state = const AsyncValue.loading();

    try {
      final result =
          await FindOrderHistoryPaginationUseCase(sl<OrderRepository>())(
            page: page,
            pageSize: pageSize,
            search: search,
            sortField: sortField,
            sortType: sortType,
            includeDetail: includeDetail ?? false,
            type: type,
          );

      state = result.when(
        success: (pagingResult) => AsyncValue.data(
          OrderPageListState(
            orders: pagingResult.items,
            pageSize: pagingResult.pageSize,
            currentPage: pagingResult.page,
            hasMore: pagingResult.hasNextPage,
            isLoadingMore: false,
            search: search,
            sortField: sortField,
            sortType: sortType,
            includeDetail: includeDetail ?? false,
            type: type,
          ),
        ),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error finding orders: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> loadMoreOrders() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.pageSize <= 0) {
      return;
    }

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.currentPage + 1;
      final result =
          await FindOrderHistoryPaginationUseCase(sl<OrderRepository>())(
            page: nextPage,
            pageSize: current.pageSize,
            search: current.search,
            sortField: current.sortField,
            sortType: current.sortType,
            includeDetail: current.includeDetail,
            type: current.type,
          );

      result.when(
        success: (pagingResult) {
          state = AsyncValue.data(
            current.copyWith(
              orders: [...current.orders, ...pagingResult.items],
              currentPage: pagingResult.page,
              hasMore: pagingResult.hasNextPage,
              isLoadingMore: false,
            ),
          );
        },
        error: (_) {
          state = AsyncValue.data(current.copyWith(isLoadingMore: false));
        },
      );
    } catch (error, _) {
      debugPrint('Error load more orders: $error');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
  }

  /// Merges socket `order_tracking` into the loaded list row when present.
  void patchOrderFromSocketTracking(OrderHistoryDetailResponse res) {
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = List<Order>.from(current.orders);
    final index = updated.indexWhere((o) => o.orderId == res.orderId);
    if (index != -1) {
      updated[index] = res.toEntity();
    } else {
      updated.insert(0, res.toEntity());
      if (kDebugMode) {
        debugPrint(
          'OrderController: patchOrderFromSocketTracking upsert order_id=${res.orderId} at head',
        );
      }
    }
    final orders = _reconcileOrdersWithSearch(updated, current.search);
    state = AsyncValue.data(current.copyWith(orders: orders));
  }

  /// Merges socket `order_status_update` into the loaded list row when present.
  void patchOrderFromSocketStatus(OrderStatusResponse res) {
    if (kDebugMode) {
      debugPrint(
        'OrderController: patchOrderFromSocketStatus '
        'order_id=${res.orderId} status=${res.status.value}',
      );
    }
    final current = state.valueOrNull;
    if (current == null) {
      if (kDebugMode) {
        debugPrint(
          'OrderController: patchOrderFromSocketStatus skip (no list state)',
        );
      }
      return;
    }
    final updated = List<Order>.from(current.orders);
    final index = updated.indexWhere((o) => o.orderId == res.orderId);
    if (index != -1) {
      updated[index] = res.mergeIntoOrder(updated[index]);
      if (kDebugMode) {
        debugPrint(
          'OrderController: patchOrderFromSocketStatus applied index=$index',
        );
      }
    } else {
      updated.insert(0, res.mergeIntoOrder(null));
      if (kDebugMode) {
        debugPrint(
          'OrderController: patchOrderFromSocketStatus upsert order_id=${res.orderId} at head',
        );
      }
    }
    final orders = _reconcileOrdersWithSearch(updated, current.search);
    state = AsyncValue.data(current.copyWith(orders: orders));
  }

  List<Order> _reconcileOrdersWithSearch(List<Order> orders, String search) {
    final allowed = allowedStatusesFromPaginationSearch(search);
    if (allowed == null) return orders;
    return orders.where((o) => allowed.contains(o.status)).toList();
  }

  Future<void> findOrderDetail({required int orderId}) async {
    try {
      final result = await FindOrderDetailUseCase(sl<OrderRepository>())(
        orderId: orderId,
      );

      result.when(
        success: (order) {
          final currentState = state.valueOrNull ?? const OrderPageListState();
          final currentOrders = currentState.orders;
          final index = currentOrders.indexWhere((o) => o.orderId == orderId);
          if (index != -1) {
            final updatedOrders = List<Order>.from(currentOrders);
            updatedOrders[index] = order;
            state = AsyncValue.data(
              currentState.copyWith(orders: updatedOrders),
            );
          }
        },
        error: (failure) {
          state = AsyncValue.error(failure.message, StackTrace.current);
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error finding order detail: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Order?> createOrder({required int cartId}) async {
    state = const AsyncValue.loading();

    try {
      final result = await CreateOrderUseCase(sl<OrderRepository>())(
        cartId: cartId,
      );

      return result.when(
        success: (order) {
          // Set state to success after creating order
          state = const AsyncValue.data(OrderPageListState());
          // Return the created order
          return order;
        },
        error: (failure) {
          state = AsyncValue.error(failure.message, StackTrace.current);
          return null;
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error creating order: $error');
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }

  /// Returns `true` when the API reported success.
  Future<bool> updateOrderStatus({
    required int orderId,
    required OrderStatus status,
  }) async {
    final currentState = state.valueOrNull;

    try {
      final result = await UpdateOrderStatusUseCase(sl<OrderRepository>())(
        orderId: orderId,
        status: status,
      );

      return result.when(
        success: (_) {
          final base = currentState ?? const OrderPageListState();
          final currentOrders = base.orders;
          final index = currentOrders.indexWhere((o) => o.orderId == orderId);
          if (index != -1) {
            final updatedOrders = List<Order>.from(currentOrders);
            updatedOrders[index] = updatedOrders[index].copyWith(
              status: status,
            );
            state = AsyncValue.data(base.copyWith(orders: updatedOrders));
          }
          return true;
        },
        error: (failure) {
          state = AsyncValue.error(failure.message, StackTrace.current);
          return false;
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error updating order status: $error');
      state = AsyncValue.error(error, stackTrace);
      return false;
    }
  }
}
