import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/usecases/find_order_detail_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'order_detail_controller.g.dart';

@riverpod
class OrderDetailController extends _$OrderDetailController {
  @override
  AsyncValue<Order?> build(String orderId) {
    return const AsyncValue.data(null);
  }

  Future<void> findOrderDetail({String? type}) async {
    final parsedOrderId = int.tryParse(orderId);
    if (parsedOrderId == null || parsedOrderId <= 0) {
      state = AsyncValue.error(
        'Invalid order id: $orderId',
        StackTrace.current,
      );
      return;
    }
    state = const AsyncValue.loading();

    try {
      final result = await FindOrderDetailUseCase(sl<OrderRepository>())(
        orderId: parsedOrderId,
        type: type,
      );
      state = result.when(
        success: (data) => AsyncValue.data(data),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error finding order detail: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void patchOrderFromSocketTracking(OrderHistoryDetailResponse res) {
    final current = state.valueOrNull;
    if (current == null || current.orderId != res.orderId) return;
    state = AsyncValue.data(res.toEntity());
  }

  void patchOrderFromSocketStatus(OrderStatusResponse res) {
    final current = state.valueOrNull;
    if (current == null || current.orderId != res.orderId) return;
    state = AsyncValue.data(res.mergeIntoOrder(current));
  }
}
