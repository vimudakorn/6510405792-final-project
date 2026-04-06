import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/domain/usecase/create_own_store_usecase.dart';
import 'package:mobile_app/features/store/presentation/state/register_store_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'register_store_controller.g.dart';

/// Register store controller for handling store registration
@riverpod
class RegisterStoreController extends _$RegisterStoreController {
  @override
  RegisterStoreState build() {
    return const RegisterStoreState.initial();
  }

  /// Register store
  Future<void> registerStore({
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
    if (state.isLoading) {
      debugPrint('Store registration already in progress');
      return;
    }

    debugPrint('Starting store registration...');
    state = const RegisterStoreState.loading();

    try {
      final useCase = CreateOwnStoreUseCase(sl<StoreRepository>());

      final result = await useCase(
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

      state = result.when(
        success: (_) {
          debugPrint('Store registration successful');
          return const RegisterStoreState.success();
        },
        error: (failure) {
          debugPrint('Store registration failed: ${failure.message}');
          return RegisterStoreState.error(failure.message);
        },
      );
    } catch (e) {
      debugPrint('Store registration exception: $e');
      state = RegisterStoreState.error('เกิดข้อผิดพลาด: ${e.toString()}');
    }
  }

  /// Clear error message
  void clearError() {
    if (state.hasError) {
      state = const RegisterStoreState.initial();
    }
  }

  /// Reset state to initial
  void reset() {
    state = const RegisterStoreState.initial();
  }
}
