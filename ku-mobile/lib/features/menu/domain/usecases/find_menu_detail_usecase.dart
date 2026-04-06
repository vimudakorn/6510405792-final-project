// Use case for finding stores paging
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/domain/repositories/menu_repository.dart';

class FindMenuDetailUseCase {
  final MenuRepository repository;

  FindMenuDetailUseCase(this.repository);

  Future<Result<Menu>> call({required int menuId}) async {
    try {
      final result = await repository.findMenuDetail(menuId: menuId);
      return result.when(
        success: (data) => Result.success(data),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to find stores paging: ${e.toString()}',
        ),
      );
    }
  }
}
