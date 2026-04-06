import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/favorite_store/domain/repositories/favorite_store_repository.dart';
import 'package:mobile_app/features/store/presentation/state/store_page_list_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'favorite_store_page_controller.g.dart';

@riverpod
class FavoriteStorePageController extends _$FavoriteStorePageController {
  @override
  AsyncValue<StorePageListState> build() {
    return const AsyncValue.data(StorePageListState());
  }

  Future<void> findFavoriteStoresPaging({
    required int page,
    required int pageSize,
    required double latitude,
    required double longitude,
  }) async {
    state = const AsyncValue.loading();

    try {
      final result = await sl<FavoriteStoreRepository>().findFavoriteStoresPaging(
        page: page,
        pageSize: pageSize,
        latitude: latitude,
        longitude: longitude,
      );
      state = result.when(
        success: (pagingResult) => AsyncValue.data(
          StorePageListState(
            stores: pagingResult.items,
            pageSize: pagingResult.pageSize,
            currentPage: pagingResult.page,
            hasMore: pagingResult.hasNextPage,
            isLoadingMore: false,
            search: '',
            sortField: 'rating',
            sortType: 'desc',
            query: null,
          ),
        ),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error loading favorite stores: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> loadMoreFavoriteStores({
    required double latitude,
    required double longitude,
  }) async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.pageSize <= 0) {
      return;
    }

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.currentPage + 1;
      final result = await sl<FavoriteStoreRepository>().findFavoriteStoresPaging(
        page: nextPage,
        pageSize: current.pageSize,
        latitude: latitude,
        longitude: longitude,
      );
      result.when(
        success: (pagingResult) {
          final newStores = [...current.stores, ...pagingResult.items];
          state = AsyncValue.data(
            current.copyWith(
              stores: newStores,
              currentPage: pagingResult.page,
              hasMore: pagingResult.hasNextPage,
              isLoadingMore: false,
            ),
          );
        },
        error: (_) {
          state = AsyncValue.data(current.copyWith(isLoadingMore: false));
        },
      );
    } catch (error, _) {
      debugPrint('Error load more favorite stores: $error');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
  }
}
