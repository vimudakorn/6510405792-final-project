import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';

class GetStoreDetailUseCase {
  final StoreRepository repository;

  GetStoreDetailUseCase(this.repository);

  Future<Result<Store>> call({
    required int storeId,
    double? latitude,
    double? longitude,
  }) async {
    return repository.getStoreDetail(
      storeId,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
