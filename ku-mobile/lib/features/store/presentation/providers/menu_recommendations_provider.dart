import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/domain/repositories/menu_repository.dart';

/// Fetches menu recommendations for the given location (for spin wheel).
/// Pass (latitude, longitude); uses k=10 by default.
final menuRecommendationsProvider =
    FutureProvider.autoDispose.family<List<Menu>, (double, double)>(
  (ref, latLng) async {
    final (lat, lng) = latLng;
    final repo = sl<MenuRepository>();
    final result = await repo.getMenuRecommendations(
      latitude: lat,
      longitude: lng,
      k: 10,
    );
    return result.when(
      success: (list) => list,
      error: (_) => <Menu>[],
    );
  },
);
