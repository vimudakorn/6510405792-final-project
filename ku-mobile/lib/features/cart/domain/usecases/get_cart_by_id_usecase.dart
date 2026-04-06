import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart';

/// Use case for getting cart by ID
class GetCartByIdUseCase {
  final CartRepository _repository;

  GetCartByIdUseCase(this._repository);

  Future<Result<Cart>> call({required int cartId}) async {
    return await _repository.getCartById(cartId: cartId);
  }
}

