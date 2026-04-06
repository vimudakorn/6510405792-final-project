import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/service_locator.dart';
import '../../domain/entities/admin.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../domain/usecase/get_admin_info_usecase.dart';

part 'get_admin_info_controller.g.dart';

@riverpod
class GetAdminInfoController extends _$GetAdminInfoController {
  @override
  AsyncValue<Admin?> build() {
    return const AsyncValue.data(null);
  }

  Future<void> loadAdminInfo() async {
    state = const AsyncValue.loading();

    try {
      final adminInfo = await GetAdminInfoUsecase(sl<AdminRepository>())();
      state = AsyncValue.data(adminInfo);
    } catch (error, stackTrace) {
      debugPrint('Error loading admin info: $error');
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void clearAdminInfo() {
    state = const AsyncValue.data(null);
  }
}
