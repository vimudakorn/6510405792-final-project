import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/cart/domain/entities/cart.dart';
import 'package:mobile_app/features/cart/domain/repositories/cart_repository.dart';

/// Use case for getting cart items
class GetCartItemsUseCase {
  final CartRepository _repository;

  GetCartItemsUseCase(this._repository);

  Future<Result<List<Cart>>> call() async {
    return await _repository.listInCart();
  }
}
