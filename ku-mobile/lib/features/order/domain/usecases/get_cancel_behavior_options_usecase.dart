import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/order/domain/entities/order_cancel_behavior_option.dart';
import 'package:mobile_app/features/order/domain/repositories/order_repository.dart';
import 'package:mobile_app/features/order/domain/types/order_cancel_actor_type.dart';

class GetCancelBehaviorOptionsUseCase {
  GetCancelBehaviorOptionsUseCase(this.repository);

  final OrderRepository repository;

  Future<Result<List<OrderCancelBehaviorOption>>> call({
    required int orderId,
    required OrderCancelActorType actorType,
  }) async {
    try {
      return await repository.getCancelBehaviorOptions(
        orderId: orderId,
        actorType: actorType,
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to load cancel options: ${e.toString()}',
        ),
      );
    }
  }
}
