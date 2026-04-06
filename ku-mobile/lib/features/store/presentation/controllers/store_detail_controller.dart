import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/features/store/domain/usecase/get_store_detail_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'store_detail_controller.g.dart';

@riverpod
class StoreDetailController extends _$StoreDetailController {
  @override
  AsyncValue<Store?> build(int storeId) {
    if (storeId > 0) {
      return const AsyncValue.loading();
    }
    return const AsyncValue.data(null);
  }

  Future<void> getStoreDetail({
    required int storeId,
    double? latitude,
    double? longitude,
  }) async {
    state = const AsyncValue.loading();

    try {
      final result = await GetStoreDetailUseCase(sl<StoreRepository>())(
        storeId: storeId,
        latitude: latitude,
        longitude: longitude,
      );

      state = result.when(
        success: (store) => AsyncValue.data(store),
        error: (failure) =>
            AsyncValue.error(failure.message, StackTrace.current),
      );
    } catch (error, stackTrace) {
      debugPrint('Error getting store detail: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
