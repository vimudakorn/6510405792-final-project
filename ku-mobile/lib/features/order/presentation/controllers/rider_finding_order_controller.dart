import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/domain/usecases/find_order_detail_usecase.dart';
import 'package:mobile_app/features/order/domain/usecases/find_order_history_pagination_usecase.dart';
import 'package:mobile_app/features/order/domain/usecases/update_order_status_usecase.dart';
import 'package:mobile_app/features/order/presentation/state/order_page_list_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rider_finding_order_controller.g.dart';

/// Controller for rider order-finding page only. Keeps finding-order state
/// separate from [OrderController] (order history, etc.).
@riverpod
class RiderFindingOrderController extends _$RiderFindingOrderController {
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
      debugPrint('Error finding orders (rider finding): $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> loadMoreOrders() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.pageSize <= 0)
      return;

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
      debugPrint('Error load more orders (rider finding): $error');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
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
      debugPrint('Error finding order detail (rider finding): $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateOrderStatus({
    required int orderId,
    required OrderStatus status,
  }) async {
    final currentState = state.valueOrNull;

    try {
      final result = await UpdateOrderStatusUseCase(sl<OrderRepository>())(
        orderId: orderId,
        status: status,
      );

      result.when(
        success: (_) {
          final base = currentState ?? const OrderPageListState();
          final currentOrders = base.orders;
          final index = currentOrders.indexWhere((o) => o.orderId == orderId);
          if (index == -1) return;
          final updatedOrders = List<Order>.from(currentOrders);
          updatedOrders[index] = updatedOrders[index].copyWith(status: status);
          state = AsyncValue.data(base.copyWith(orders: updatedOrders));
        },
        error: (failure) {
          state = AsyncValue.error(failure.message, StackTrace.current);
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error updating order status (rider finding): $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
