import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/features/order/domain/usecases/find_order_history_pagination_usecase.dart';
import 'package:mobile_app/features/order/presentation/providers/mock_rider_active_order_provider.dart';
import 'package:mobile_app/features/rider/presentation/controllers/get_rider_detail_controller.dart';

/// Provider that returns the single order this rider is currently working on
/// (status: preparing, picking_up, delivering, arrived), or null if none.
/// Does not use [orderControllerProvider] so rider home history state is preserved.
/// In mock mode, uses [mockRiderActiveOrderProvider] when set (after rider accepts on finding page).
final riderActiveOrderProvider = FutureProvider.autoDispose<Order?>((
  ref,
) async {
  if (isMockModeEnabled()) {
    final mockOrder = ref.watch(mockRiderActiveOrderProvider);
    if (mockOrder != null) return mockOrder;
  }

  final riderState = ref.watch(getRiderDetailControllerProvider);
  final riderId = riderState.valueOrNull?.riderId;
  if (riderId == null) return null;

  final useCase = FindOrderHistoryPaginationUseCase(sl<OrderRepository>());
  const activeStatuses = [
    OrderStatus.preparing,
    OrderStatus.pickingUp,
    OrderStatus.delivering,
    OrderStatus.arrived,
  ];
  final statusSearch = activeStatuses.map((s) => 'status=${s.value}').join('|');
  final search = 'rider_id=$riderId,$statusSearch';

  final result = await useCase(
    page: 1,
    pageSize: 1,
    search: search,
    sortField: 'created_at',
    sortType: 'desc',
    includeDetail: false,
    type: 'rider',
  );

  return result.when(
    success: (p) => p.items.isNotEmpty ? p.items.first : null,
    error: (_) => null,
  );
});
