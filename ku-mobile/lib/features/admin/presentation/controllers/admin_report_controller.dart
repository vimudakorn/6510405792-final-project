import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';
import 'package:mobile_app/features/admin/domain/usecase/find_admin_directory_pagination_usecase.dart';
import 'package:mobile_app/features/admin/presentation/state/admin_report_state.dart';

class AdminReportController
    extends StateNotifier<AsyncValue<AdminReportState>> {
  AdminReportController() : super(const AsyncValue.loading());

  Future<void> loadUnverifiedReport() async {
    state = const AsyncValue.loading();

    try {
      final usecase = FindAdminDirectoryPaginationUsecase(
        sl<AdminRepository>(),
      );

      final results = await Future.wait([
        usecase(
          type: AdminDirectoryType.store,
          offset: 0,
          size: 20,
          search: 'is_verify=false',
          sortBy: 'created_at',
          sortType: 'desc',
        ),
        usecase(
          type: AdminDirectoryType.rider,
          offset: 0,
          size: 20,
          search: 'is_verify=false',
          sortBy: 'created_at',
          sortType: 'desc',
        ),
      ]);

      final storeResult = results[0];
      final riderResult = results[1];

      final stores = storeResult.when(
        success: (data) => data.items,
        error: (_) => const <AdminDirectoryItem>[],
      );
      final riders = riderResult.when(
        success: (data) => data.items,
        error: (_) => const <AdminDirectoryItem>[],
      );

      state = AsyncValue.data(
        AdminReportState(unverifiedStores: stores, unverifiedRiders: riders),
      );
    } catch (error, stackTrace) {
      debugPrint('Error loading admin report: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> verifyStore({required String storeId}) async {
    final current = state.valueOrNull;
    final id = int.tryParse(storeId);
    if (current == null || id == null) {
      return false;
    }

    final result = await sl<AdminRepository>().verifyStore(storeId: id);
    return result.when(
      success: (_) {
        state = AsyncValue.data(
          AdminReportState(
            unverifiedStores: current.unverifiedStores
                .where((item) => item.id != storeId)
                .toList(),
            unverifiedRiders: current.unverifiedRiders,
          ),
        );
        return true;
      },
      error: (_) => false,
    );
  }

  Future<bool> verifyRider({required String riderId}) async {
    final current = state.valueOrNull;
    final id = int.tryParse(riderId);
    if (current == null || id == null) {
      return false;
    }

    final result = await sl<AdminRepository>().verifyRider(riderId: id);
    return result.when(
      success: (_) {
        state = AsyncValue.data(
          AdminReportState(
            unverifiedStores: current.unverifiedStores,
            unverifiedRiders: current.unverifiedRiders
                .where((item) => item.id != riderId)
                .toList(),
          ),
        );
        return true;
      },
      error: (_) => false,
    );
  }
}

final adminReportControllerProvider =
    StateNotifierProvider<AdminReportController, AsyncValue<AdminReportState>>(
      (ref) => AdminReportController(),
    );
