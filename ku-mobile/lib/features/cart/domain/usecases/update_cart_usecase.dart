import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/cart/data/models/request/cart_update_request.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart';

/// Use case for updating a cart by cart ID
class UpdateCartUseCase {
  final CartRepository _repository;

  UpdateCartUseCase(this._repository);

  Future<Result<void>> call({
    required int cartId,
    required CartUpdateRequest request,
  }) async {
    return await _repository.updateCart(
      cartId: cartId,
      request: request,
    );
  }
}

