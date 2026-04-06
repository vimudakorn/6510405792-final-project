import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/domain/repositories/menu_repository.dart';
import 'package:mobile_app/features/menu/domain/usecases/find_menu_detail_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'menu_detail_controller.g.dart';

@riverpod
class MenuDetailController extends _$MenuDetailController {
  @override
  AsyncValue<Menu?> build() {
    return const AsyncValue.data(null);
  }

  Future<void> findMenuDetail({required int menuId}) async {
    state = const AsyncValue.loading();

    try {
      final menus = await FindMenuDetailUseCase(sl<MenuRepository>())(
        menuId: menuId,
      );
      state = menus.when(
        success: (data) => AsyncValue.data(data),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error finding menu detail: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
