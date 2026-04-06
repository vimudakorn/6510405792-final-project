import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';
import 'package:mobile_app/features/admin/domain/usecase/find_admin_directory_pagination_usecase.dart';
import 'package:mobile_app/features/admin/presentation/state/admin_user_page_list_state.dart';

class AdminUserListController
    extends StateNotifier<AsyncValue<AdminUserPageListState>> {
  AdminUserListController()
    : super(const AsyncValue.data(AdminUserPageListState()));

  /// Must match every request `size` and [AdminUserPageListState.pageSize].
  /// Do not use server-reported pageSize for requests — APIs often return a
  /// nominal pageSize larger than the row count, which breaks `hasMore` heuristics.
  static const int _pageSize = 10;

  /// Next `offset` query value for admin directory APIs: **0-based page index**
  /// (server computes row skip as `offset * size`). Matches
  /// [offset_pagination.PageOptionsDto] in ku-food-delivery-and-pick-up.
  static int _nextPageIndexQuery(int loadedItemCount) {
    if (loadedItemCount <= 0) return 0;
    return (loadedItemCount + _pageSize - 1) ~/ _pageSize;
  }

  Future<void> fetchFirstPage({
    required AdminDirectoryType type,
    String search = '',
    String sortBy = 'created_at',
    String sortType = 'desc',
  }) async {
    state = const AsyncValue.loading();

    try {
      final result =
          await FindAdminDirectoryPaginationUsecase(sl<AdminRepository>())(
            type: type,
            offset: 0,
            size: _pageSize,
            search: search,
            sortBy: sortBy,
            sortType: sortType,
          );

      state = result.when(
        success: (pagingResult) => AsyncValue.data(
          AdminUserPageListState(
            items: pagingResult.items,
            selectedType: type,
            pageSize: _pageSize,
            currentPage: pagingResult.page,
            hasMore: pagingResult.hasNextPage,
            isLoadingMore: false,
            search: search,
            sortBy: sortBy,
            sortType: sortType,
          ),
        ),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error fetching admin directory page: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    try {
      final nextPageIndex = _nextPageIndexQuery(current.items.length);

      final result =
          await FindAdminDirectoryPaginationUsecase(sl<AdminRepository>())(
            type: current.selectedType,
            offset: nextPageIndex,
            size: _pageSize,
            search: current.search,
            sortBy: current.sortBy,
            sortType: current.sortType,
          );

      result.when(
        success: (pagingResult) {
          final newChunk = pagingResult.items;
          final hasMore = newChunk.isEmpty
              ? false
              : pagingResult.hasNextPage;
          state = AsyncValue.data(
            current.copyWith(
              items: [...current.items, ...newChunk],
              currentPage: pagingResult.page,
              hasMore: hasMore,
              isLoadingMore: false,
            ),
          );
        },
        error: (_) {
          state = AsyncValue.data(current.copyWith(isLoadingMore: false));
        },
      );
    } catch (error) {
      debugPrint('Error loading more admin directory records: $error');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
  }
}

final adminUserListControllerProvider =
    StateNotifierProvider<
      AdminUserListController,
      AsyncValue<AdminUserPageListState>
    >((ref) => AdminUserListController());
