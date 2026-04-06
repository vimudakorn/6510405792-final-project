import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/store/domain/entities/store_category.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';

/// All store categories from GET /store-category (filter + register/edit forms).
final storeCategoriesProvider =
    FutureProvider.autoDispose<List<StoreCategory>>((ref) async {
  final repo = sl<StoreRepository>();
  final result = await repo.getStoreCategories();
  return result.when(
    success: (list) => list,
    error: (_) => <StoreCategory>[],
  );
});
