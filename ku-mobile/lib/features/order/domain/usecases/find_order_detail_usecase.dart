// Use case for finding order detail
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';

class FindOrderDetailUseCase {
  final OrderRepository repository;

  FindOrderDetailUseCase(this.repository);

  Future<Result<Order>> call({required int orderId, String? type}) async {
    try {
      final result = await repository.findOrderDetail(
        orderId: orderId,
        type: type,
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
          message: 'Failed to find order detail: ${e.toString()}',
        ),
      );
    }
  }
}

