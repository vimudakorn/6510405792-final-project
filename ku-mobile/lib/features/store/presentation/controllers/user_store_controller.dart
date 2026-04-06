import 'package:flutter/cupertino.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/features/store/domain/usecase/get_own_store_usecase.dart';
import 'package:mobile_app/features/store/domain/usecase/load_store_usecase.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_store_controller.g.dart';

@riverpod
class UserStoreController extends _$UserStoreController {
  @override
  AsyncValue<Store?> build() {
    return const AsyncValue.data(null);
  }

  Future<void> getOwnStore() async {
    state = const AsyncValue.loading();
    try {
      final result = await GetOwnStoreUseCase(sl<StoreRepository>())();
      state = AsyncValue.data(result);
    } catch (error, stackTrace) {
      debugPrint('Error getting own store: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Load store with fallback logic:
  /// 1. Try local storage first
  /// 2. If not found, fetch from API
  /// 3. If unauthorized, logout is handled automatically by Repository
  Future<void> loadStore() async {
    state = const AsyncValue.loading();
    try {
      final useCase = LoadStoreUseCase(sl<StoreRepository>());

      final result = await useCase();

      result.when(
        success: (store) {
          state = AsyncValue.data(store);
        },
        error: (failure) {
          // If unauthorized, state will be set to null (user will be logged out)
          if (failure.isAuthFailure) {
            debugPrint('Unauthorized - user will be logged out');
            state = const AsyncValue.data(null);
          } else {
            state = AsyncValue.error(failure.userMessage, StackTrace.current);
          }
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error loading store: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clearStore() {
    state = const AsyncValue.data(null);
  }

  Future<Result<void>> updateOwnStore({
    required String name,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
    required StoreType storeType,
    required StoreStatus storeStatus,
    List<int>? storeCategoryIds,
    List<OpenTime>? openTimes,
  }) async {
    try {
      final result = await sl<StoreRepository>().updateOwnStore(
        name: name,
        phoneNumber: phoneNumber,
        address: address,
        latitude: latitude,
        longitude: longitude,
        storeType: storeType,
        storeStatus: storeStatus,
        storeCategoryIds: storeCategoryIds,
        openTimes: openTimes,
      );
      return result;
    } catch (error) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to update store: $error'),
      );
    }
  }

  Future<Result<void>> uploadOwnStoreImage({
    required String filePath,
  }) async {
    try {
      return await sl<StoreRepository>().uploadOwnStoreImage(filePath: filePath);
    } catch (error) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to upload store image: $error'),
      );
    }
  }

  Future<Result<void>> deleteOwnStoreImage() async {
    try {
      return await sl<StoreRepository>().deleteOwnStoreImage();
    } catch (error) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to delete store image: $error'),
      );
    }
  }
}
