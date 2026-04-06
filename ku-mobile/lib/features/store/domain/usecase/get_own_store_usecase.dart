import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';

class GetOwnStoreUseCase {
  final StoreRepository repository;

  GetOwnStoreUseCase(this.repository);

  Future<Store> call() async {
    final result = await repository.getOwnStore();
    return result.data;
  }
}
