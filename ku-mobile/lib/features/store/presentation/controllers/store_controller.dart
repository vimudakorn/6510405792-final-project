import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/domain/usecase/create_own_store_usecase.dart';
import 'package:mobile_app/features/store/domain/usecase/find_store_paging_usecase.dart';
import 'package:mobile_app/features/store/presentation/state/store_page_list_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'store_controller.g.dart';

@riverpod
class StoreController extends _$StoreController {
  @override
  AsyncValue<StorePageListState> build() {
    return const AsyncValue.data(StorePageListState());
  }

  Future<void> findStoresPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
    String? query,
    required double latitude,
    required double longitude,
  }) async {
    state = const AsyncValue.loading();

    try {
      final result = await FindStorePagingUseCase(sl<StoreRepository>())(
        page: page,
        pageSize: pageSize,
        search: search,
        sortField: sortField,
        sortType: sortType,
        query: query,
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
            search: search,
            sortField: sortField,
            sortType: sortType,
            query: query,
          ),
        ),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error finding stores: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Load next page and append to list. Uses pageSize from first response.
  Future<void> loadMoreStores({
    required double latitude,
    required double longitude,
  }) async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.pageSize <= 0)
      return;

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.currentPage + 1;
      final result = await FindStorePagingUseCase(sl<StoreRepository>())(
        page: nextPage,
        pageSize: current.pageSize,
        search: current.search,
        sortField: current.sortField,
        sortType: current.sortType,
        query: current.query,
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
      debugPrint('Error load more stores: $error');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> createOwnStore({
    required String name,
    String? description,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
    required StoreType storeType,
    List<int>? storeCategories,
    List<OpenTime>? openTimes,
  }) async {
    state = const AsyncValue.loading();
    try {
      await CreateOwnStoreUseCase(sl<StoreRepository>()).call(
        name: name,
        description: description,
        phoneNumber: phoneNumber,
        address: address,
        latitude: latitude,
        longitude: longitude,
        storeType: storeType,
        storeCategories: storeCategories,
        openTimes: openTimes,
      );
    } catch (error, stackTrace) {
      debugPrint('Error creating own store: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
