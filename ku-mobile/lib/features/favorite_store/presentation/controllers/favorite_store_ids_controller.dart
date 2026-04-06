import 'package:flutter/rendering.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/favorite_store/domain/repositories/favorite_store_repository.dart';
import 'package:mobile_app/features/favorite_store/presentation/state/favorite_store_ids_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'favorite_store_ids_controller.g.dart';

@Riverpod(keepAlive: true)
class FavoriteStoreIdsController extends _$FavoriteStoreIdsController {
  @override
  AsyncValue<FavoriteStoreIdsState> build() {
    Future.microtask(_hydrate);
    return const AsyncValue.data(FavoriteStoreIdsState.initial);
  }

  Future<void> _hydrate() async {
    final repo = sl<FavoriteStoreRepository>();
    try {
      final cached = await repo.getCachedFavoriteStoreIds();
      state = AsyncValue.data(
        FavoriteStoreIdsState(
          ids: cached.toSet(),
          pendingStoreIds: state.valueOrNull?.pendingStoreIds ?? {},
        ),
      );
      final remote = await repo.fetchAndCacheFavoriteStoreIdList();
      remote.when(
        success: (ids) {
          state = AsyncValue.data(
            FavoriteStoreIdsState(
              ids: ids.toSet(),
              pendingStoreIds: state.valueOrNull?.pendingStoreIds ?? {},
            ),
          );
        },
        error: (_) {},
      );
    } catch (e) {
      debugPrint('FavoriteStoreIds hydrate error: $e');
      state = AsyncValue.data(
        FavoriteStoreIdsState(
          ids: state.valueOrNull?.ids ?? {},
          pendingStoreIds: state.valueOrNull?.pendingStoreIds ?? {},
        ),
      );
    }
  }

  bool isFavorite(int storeId) =>
      state.valueOrNull?.ids.contains(storeId) ?? false;

  bool isPending(int storeId) =>
      state.valueOrNull?.pendingStoreIds.contains(storeId) ?? false;

  Future<void> refreshFromServer() async {
    final repo = sl<FavoriteStoreRepository>();
    final remote = await repo.fetchAndCacheFavoriteStoreIdList();
    remote.when(
      success: (ids) {
        state = AsyncValue.data(
          FavoriteStoreIdsState(
            ids: ids.toSet(),
            pendingStoreIds: state.valueOrNull?.pendingStoreIds ?? {},
          ),
        );
      },
      error: (_) {},
    );
  }

  Future<void> toggleFavorite(int storeId) async {
    final current = state.valueOrNull;
    if (current == null || current.pendingStoreIds.contains(storeId)) return;

    final repo = sl<FavoriteStoreRepository>();
    final wasFavorite = current.ids.contains(storeId);

    state = AsyncValue.data(
      current.copyWith(
        pendingStoreIds: {...current.pendingStoreIds, storeId},
      ),
    );

    var nextIds = {...current.ids};
    final nextPending = {...current.pendingStoreIds}..remove(storeId);

    try {
      if (wasFavorite) {
        final result = await repo.removeFavoriteStore(storeId);
        if (result.isSuccess) {
          nextIds.remove(storeId);
          await repo.saveCachedFavoriteStoreIds(nextIds.toList());
          state = AsyncValue.data(
            FavoriteStoreIdsState(
              ids: nextIds,
              pendingStoreIds: nextPending,
            ),
          );
        } else {
          state = AsyncValue.data(
            FavoriteStoreIdsState(
              ids: current.ids,
              pendingStoreIds: nextPending,
            ),
          );
        }
      } else {
        final result = await repo.addFavoriteStore(storeId);
        if (result.isSuccess) {
          final outcome = result.data;
          if (outcome == FavoriteStoreAddOutcome.created ||
              outcome == FavoriteStoreAddOutcome.alreadyExists) {
            nextIds.add(storeId);
          }
          await repo.saveCachedFavoriteStoreIds(nextIds.toList());
          state = AsyncValue.data(
            FavoriteStoreIdsState(
              ids: nextIds,
              pendingStoreIds: nextPending,
            ),
          );
        } else {
          state = AsyncValue.data(
            FavoriteStoreIdsState(
              ids: current.ids,
              pendingStoreIds: nextPending,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('toggleFavorite error: $e');
      state = AsyncValue.data(
        FavoriteStoreIdsState(
          ids: current.ids,
          pendingStoreIds: nextPending,
        ),
      );
    }
  }
}
