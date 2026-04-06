import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/domain/usecases/find_order_history_pagination_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'new_orders_controller.g.dart';

/// Provider for new orders (pending orders for specific store)
@Riverpod(keepAlive: true)
class NewOrdersController extends _$NewOrdersController {
  /// Set when [findNewOrders] succeeds; used to accept socket events only for
  /// this store (`order_status_update` / `order_tracking` with `pending`).
  int? _newOrdersStoreId;

  @override
  AsyncValue<List<Order>> build() {
    return const AsyncValue.data([]);
  }

  Future<void> findNewOrders({
    required int storeId,
    required int page,
    required int pageSize,
    required String sortField,
    required String sortType,
  }) async {
    state = const AsyncValue.loading();

    try {
      // Build search string: "store_id=<store_id>,status=pending"
      final search = 'store_id=$storeId,status=${OrderStatus.pending.value}';

      final result =
          await FindOrderHistoryPaginationUseCase(sl<OrderRepository>())(
            page: page,
            pageSize: pageSize,
            search: search,
            sortField: sortField,
            sortType: sortType,
            type: 'store',
          );

      state = result.when(
        success: (pagingResult) {
          _newOrdersStoreId = storeId;
          return AsyncValue.data(pagingResult.items);
        },
        error: (failure) {
          _newOrdersStoreId = null;
          return AsyncValue.error(failure.message, StackTrace.current);
        },
      );
    } catch (error, stackTrace) {
      _newOrdersStoreId = null;
      debugPrint('Error finding new orders: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  bool _isSocketForThisStore(int storeId) =>
      _newOrdersStoreId != null && storeId == _newOrdersStoreId;

  /// Removes one order from the new-orders carousel (e.g. after accept/reject API success).
  void removeNewOrderIfPresent(int orderId) {
    final list = state.valueOrNull;
    if (list == null || list.isEmpty) return;
    if (!list.any((o) => o.orderId == orderId)) return;
    state = AsyncValue.data(
      list.where((o) => o.orderId != orderId).toList(),
    );
  }

  void patchOrderFromSocketTracking(OrderHistoryDetailResponse res) {
    if (!_isSocketForThisStore(res.storeInfo.storeId)) return;
    final list = state.valueOrNull;
    if (list == null) return;
    final entity = res.toEntity();
    if (entity.status != OrderStatus.pending) {
      state = AsyncValue.data(
        list.where((o) => o.orderId != res.orderId).toList(),
      );
      return;
    }
    final next = List<Order>.from(list);
    final index = next.indexWhere((o) => o.orderId == res.orderId);
    if (index != -1) {
      next[index] = entity;
    } else {
      next.insert(0, entity);
      if (kDebugMode) {
        debugPrint(
          'NewOrdersController: socket tracking upsert pending order_id=${res.orderId}',
        );
      }
    }
    state = AsyncValue.data(next);
  }

  void patchOrderFromSocketStatus(OrderStatusResponse res) {
    if (!_isSocketForThisStore(res.storeInfo.storeId)) return;
    final list = state.valueOrNull;
    if (list == null) return;

    if (res.status != OrderStatus.pending) {
      if (list.any((o) => o.orderId == res.orderId)) {
        state = AsyncValue.data(
          list.where((o) => o.orderId != res.orderId).toList(),
        );
      }
      return;
    }

    final next = List<Order>.from(list);
    final index = next.indexWhere((o) => o.orderId == res.orderId);
    final merged = index == -1
        ? res.mergeIntoOrder(null)
        : res.mergeIntoOrder(next[index]);
    if (index != -1) {
      next[index] = merged;
    } else {
      next.insert(0, merged);
      if (kDebugMode) {
        debugPrint(
          'NewOrdersController: socket status upsert pending order_id=${res.orderId}',
        );
      }
    }
    state = AsyncValue.data(next);
  }
}
