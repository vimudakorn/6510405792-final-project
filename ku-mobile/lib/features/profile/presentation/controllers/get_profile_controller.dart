import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/entities/profile.dart';
import '../../domain/usecase/get_profile_usecase.dart';
import '../../../../core/di/service_locator.dart';

part 'get_profile_controller.g.dart';

@Riverpod(keepAlive: true)
class GetProfileController extends _$GetProfileController {
  @override
  AsyncValue<Profile?> build() {
    return const AsyncValue.data(null);
  }

  /// Load user profile
  Future<void> loadProfile() async {
    state = AsyncValue<Profile?>.loading().copyWithPrevious(state);

    try {
      final profile = await GetProfileUsecase(sl<ProfileRepository>())();
      state = AsyncValue.data(profile);
    } catch (error, stackTrace) {
      debugPrint('Error loading profile: $error');
      final previous = state;
      state = AsyncValue<Profile?>.error(
        error,
        stackTrace,
      ).copyWithPrevious(previous);
    }
  }

  /// Clear profile data
  void clearProfile() {
    state = const AsyncValue.data(null);
  }
}
