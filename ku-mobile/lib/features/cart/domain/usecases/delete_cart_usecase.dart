import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart';

/// Use case for deleting a cart by cart ID
class DeleteCartUseCase {
  final CartRepository _repository;

  DeleteCartUseCase(this._repository);

  Future<Result<void>> call({required int cartId}) async {
    return await _repository.deleteCart(cartId: cartId);
  }
}
