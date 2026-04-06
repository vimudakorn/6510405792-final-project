// Use case for creating a new order
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';

class CreateOrderUseCase {
  final OrderRepository repository;

  CreateOrderUseCase(this.repository);

  Future<Result<Order>> call({
    required int cartId,
  }) async {
    try {
      final result = await repository.createOrder(
        cartId: cartId,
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
          message: 'Failed to create order: ${e.toString()}',
        ),
      );
    }
  }
}

