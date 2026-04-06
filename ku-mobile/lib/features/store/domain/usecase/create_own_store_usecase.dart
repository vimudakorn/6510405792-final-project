import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/store/domain/entities/open_time.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';
import 'package:mobile_app/core/types/store_type.dart';

class CreateOwnStoreUseCase {
  final StoreRepository repository;

  CreateOwnStoreUseCase(this.repository);

  Future<Result<void>> call({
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
    try {
      final result = await repository.createOwnStore(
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
      return result.when(
        success: (data) => Result.success(data),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to create own store: ${e.toString()}',
        ),
      );
    }
  }
}
