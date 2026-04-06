import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/domain/repositories/menu_repository.dart';

class FindOwnMenuListUseCase {
  final MenuRepository repository;

  FindOwnMenuListUseCase(this.repository);

  Future<Result<List<Menu>>> call() async {
    try {
      final result = await repository.findOwnMenusList();
      return result.when(
        success: (data) => Result.success(data),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to find own menus: ${e.toString()}',
        ),
      );
    }
  }
}
