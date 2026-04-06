import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/service_locator.dart';
import '../../domain/entities/rider_detail.dart';
import '../../domain/repositories/rider_repository.dart';
import '../../domain/usecase/get_rider_detail_usecase.dart';

part 'get_rider_detail_controller.g.dart';

@riverpod
class GetRiderDetailController extends _$GetRiderDetailController {
  @override
  AsyncValue<RiderDetail?> build() {
    return const AsyncValue.data(null);
  }

  /// Load rider detail (info) from API.
  Future<void> loadRiderDetail() async {
    state = const AsyncValue.loading();

    try {
      final riderDetail = await GetRiderDetailUsecase(sl<RiderRepository>())();
      state = AsyncValue.data(riderDetail);
    } catch (error, stackTrace) {
      debugPrint('Error loading rider detail: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Clear rider detail data.
  void clearRiderDetail() {
    state = const AsyncValue.data(null);
  }
}
