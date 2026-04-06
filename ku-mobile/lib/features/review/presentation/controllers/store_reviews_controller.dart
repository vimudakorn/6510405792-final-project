import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/review/domain/repositories/review_repository.dart';
import 'package:mobile_app/features/review/presentation/state/store_review_page_list_state.dart';

final storeReviewsControllerProvider = StateNotifierProvider.autoDispose
    .family<StoreReviewsController, AsyncValue<StoreReviewPageListState>, int>(
  (ref, storeId) => StoreReviewsController(storeId: storeId),
);

class StoreReviewsController
    extends StateNotifier<AsyncValue<StoreReviewPageListState>> {
  StoreReviewsController({required this.storeId})
      : super(const AsyncValue.data(StoreReviewPageListState()));

  final int storeId;

  Future<void> findStoreReviewsPaging({
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
  }) async {
    state = const AsyncValue.loading();
    try {
      final result = await sl<ReviewRepository>().findStoreReviewsPagination(
        storeId: storeId,
        page: page,
        pageSize: pageSize,
        search: search,
        sortField: sortField,
        sortType: sortType,
      );
      state = result.when(
        success: (paging) => AsyncValue.data(
          StoreReviewPageListState(
            reviews: paging.items,
            pageSize: paging.pageSize,
            currentPage: paging.page,
            hasMore: paging.hasNextPage,
            isLoadingMore: false,
            search: search,
            sortField: sortField,
            sortType: sortType,
          ),
        ),
        error: (failure) => AsyncValue.error(
          failure.message,
          StackTrace.current,
        ),
      );
    } catch (e, st) {
      debugPrint('Error finding store reviews: $e');
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadMoreStoreReviews() async {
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
      final result = await sl<ReviewRepository>().findStoreReviewsPagination(
        storeId: storeId,
        page: nextPage,
        pageSize: current.pageSize,
        search: current.search,
        sortField: current.sortField,
        sortType: current.sortType,
      );

      result.when(
        success: (paging) {
          final merged = [...current.reviews, ...paging.items];
          state = AsyncValue.data(
            current.copyWith(
              reviews: merged,
              currentPage: paging.page,
              hasMore: paging.hasNextPage,
              isLoadingMore: false,
            ),
          );
        },
        error: (_) {
          state = AsyncValue.data(current.copyWith(isLoadingMore: false));
        },
      );
    } catch (e) {
      debugPrint('Error load more store reviews: $e');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
  }
}
