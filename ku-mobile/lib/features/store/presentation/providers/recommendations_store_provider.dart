import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/domain/repositories/store_repository.dart';

/// Fetches recommended stores for the given location.
/// Pass (latitude, longitude); when either is null or not yet available, use a default or skip.
final recommendationsStoreProvider =
    FutureProvider.autoDispose.family<List<Store>, (double, double)>(
  (ref, latLng) async {
    final (lat, lng) = latLng;
    final repo = sl<StoreRepository>();
    final result = await repo.getRecommendations(
      latitude: lat,
      longitude: lng,
    );
    return result.when(
      success: (list) => list,
      error: (_) => <Store>[],
    );
  },
);
