import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/admin/domain/usecase/find_behavior_score_deductions_usecase.dart';
import 'package:mobile_app/features/admin/presentation/routes/admin_behavior_deductions_route_args.dart';
import 'package:mobile_app/features/admin/presentation/state/admin_behavior_deductions_list_state.dart';

class AdminBehaviorDeductionsController
    extends StateNotifier<AsyncValue<AdminBehaviorDeductionsListState>> {
  AdminBehaviorDeductionsController(this._q)
    : super(const AsyncValue.data(AdminBehaviorDeductionsListState()));

  final String _q;

  static const int _pageSize = 10;

  /// 0-based page index for query `offset` (server row skip = offset * size).
  static int _nextPageIndexQuery(int loadedItemCount) {
    if (loadedItemCount <= 0) return 0;
    return (loadedItemCount + _pageSize - 1) ~/ _pageSize;
  }

  Future<void> fetchFirstPage() async {
    state = const AsyncValue.loading();

    try {
      final result =
          await FindBehaviorScoreDeductionsUsecase(sl<AdminRepository>())(
            q: _q,
            offset: 0,
            size: _pageSize,
          );

      state = result.when(
        success: (pagingResult) => AsyncValue.data(
          AdminBehaviorDeductionsListState(
            items: pagingResult.items,
            pageSize: _pageSize,
            currentPage: pagingResult.page,
            hasMore: pagingResult.hasNextPage,
            isLoadingMore: false,
          ),
        ),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error fetching behavior deductions: $error');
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
          await FindBehaviorScoreDeductionsUsecase(sl<AdminRepository>())(
            q: _q,
            offset: nextPageIndex,
            size: _pageSize,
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
      debugPrint('Error loading more behavior deductions: $error');
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    }
  }
}

final adminBehaviorDeductionsControllerProvider = StateNotifierProvider
    .autoDispose
    .family<
      AdminBehaviorDeductionsController,
      AsyncValue<AdminBehaviorDeductionsListState>,
      AdminBehaviorDeductionsRouteArgs
    >((ref, args) {
      return AdminBehaviorDeductionsController(args.q);
    });
