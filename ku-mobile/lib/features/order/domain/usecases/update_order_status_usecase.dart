// Use case for updating order status
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

class UpdateOrderStatusUseCase {
  final OrderRepository repository;

  UpdateOrderStatusUseCase(this.repository);

  Future<Result<void>> call({
    required int orderId,
    required OrderStatus status,
    String? behaviorEventCode,
    String? comment,
    String? cancelType,
  }) async {
    try {
      final result = await repository.updateOrderStatus(
        orderId: orderId,
        status: status,
        behaviorEventCode: behaviorEventCode,
        comment: comment,
        cancelType: cancelType,
      );
      return result.when(
        success: (data) => Result.success(data),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update order status: ${e.toString()}',
        ),
      );
    }
  }
}
