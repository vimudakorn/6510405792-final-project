import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';

/// Use case for loading store with fallback logic:
/// 1. Try to load from local storage first
/// 2. If not found, fetch from API
/// 3. If unauthorized (401), logout is handled automatically by Repository
class LoadStoreUseCase {
  final StoreRepository storeRepository;

  LoadStoreUseCase(this.storeRepository);

  Future<Result<Store?>> call() async {
    try {
      // Step 1: Try to load from local storage first
      final storedResult = await storeRepository.getStoredStore();

      final storedStore = storedResult.when(
        success: (store) => store,
        error: (_) => null,
      );

      // If found in local storage, return it
      if (storedStore != null) {
        return Result.success(storedStore);
      }

      // Step 2: Not found in local storage, fetch from API
      // Repository will handle unauthorized and logout automatically
      final apiResult = await storeRepository.getOwnStore();

      return apiResult.when(
        success: (store) {
          // Store will be saved to local storage automatically by repository
          return Result.success(store);
        },
        error: (failure) {
          // Unauthorized is already handled by Repository
          return Result.failure(failure);
        },
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to load store: ${e.toString()}'),
      );
    }
  }
}
