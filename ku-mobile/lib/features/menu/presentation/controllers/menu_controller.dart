import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/domain/repositories/menu_repository.dart';
import 'package:mobile_app/features/menu/domain/usecases/find_menu_list_usecase.dart';
import 'package:mobile_app/features/menu/domain/usecases/find_own_menu_list_usecase.dart';
import 'package:mobile_app/features/store/presentation/controllers/user_store_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'menu_controller.g.dart';

@riverpod
class MenuController extends _$MenuController {
  @override
  AsyncValue<List<Menu>> build() {
    return const AsyncValue.data([]);
  }

  Future<void> findMenusList({required int storeId}) async {
    state = const AsyncValue.loading();

    try {
      final menus = await FindMenuListUseCase(sl<MenuRepository>())(
        storeId: storeId,
      );
      state = menus.when(
        success: (data) => AsyncValue.data(data),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error finding stores: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  // Future<void> createOwnMenu({
  //   required String name,
  //   String? description,
  //   required String phoneNumber,
  //   required String address,
  //   required double latitude,
  //   required double longitude,
  //   required StoreType storeType,
  //   List<int>? storeCategories,
  //   List<OpenTime>? openTimes,
  // }) async {
  //   state = const AsyncValue.loading();
  //   try {
  //     await CreateOwnMenuUseCase(sl<MenuRepository>()).call(
  //       name: name,
  //       description: description,
  //       phoneNumber: phoneNumber,
  //       address: address,
  //       latitude: latitude,
  //       longitude: longitude,
  //       storeType: storeType,
  //       storeCategories: storeCategories,
  //       openTimes: openTimes,
  //     );
  //   } catch (error, stackTrace) {
  //     debugPrint('Error creating own store: $error');
  //     state = AsyncValue.error(error, stackTrace);
  //   }
  // }
}

/// Provider for fetching menu list of owned store.
/// Groups menus by menuTopic.
final storeMenusByTopicProvider = FutureProvider<Map<String, List<Menu>>>((
  ref,
) async {
  // Get store from userStoreControllerProvider
  final storeState = ref.watch(userStoreControllerProvider);

  return storeState.when(
    data: (store) {
      if (store == null) {
        return <String, List<Menu>>{};
      }

      // Call own-menu usecase for store layout: GET /menu (findOwnMenu)
      final useCase = FindOwnMenuListUseCase(sl<MenuRepository>());
      return useCase().then((result) {
        return result.when(
          success: (menus) {
            // Group menus by menuTopic
            final Map<String, List<Menu>> groupedMenus = {};

            for (final menu in menus) {
              final topic = menu.menuTopic;
              if (!groupedMenus.containsKey(topic)) {
                groupedMenus[topic] = [];
              }
              groupedMenus[topic]!.add(menu);
            }

            return groupedMenus;
          },
          error: (failure) {
            throw Exception(failure.message);
          },
        );
      });
    },
    loading: () => Future.value(<String, List<Menu>>{}),
    error: (error, _) {
      throw error;
    },
  );
});
