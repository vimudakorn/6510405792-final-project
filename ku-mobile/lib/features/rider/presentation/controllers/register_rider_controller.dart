import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/error/failures.dart';
import '../../domain/repositories/rider_repository.dart';
import '../../domain/usecase/register_rider_usecase.dart';

part 'register_rider_controller.g.dart';

/// Controller for rider registration page. Uses [AsyncValue] like other
/// controllers in the project; does not duplicate [Result] from repository.
@riverpod
class RegisterRiderController extends _$RegisterRiderController {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  /// Submits rider registration (maps repository [Result] to [AsyncValue]).
  Future<void> registerRider({
    required String studentCardFrontPath,
    required String studentCardBackPath,
    required String firstName,
    required String lastName,
    required String studentId,
    required String faculty,
    required String department,
  }) async {
    if (state.isLoading) {
      debugPrint('Rider registration already in progress');
      return;
    }

    debugPrint('Starting rider registration...');
    state = const AsyncValue.loading();

    try {
      final useCase = RegisterRiderUseCase(sl<RiderRepository>());
      final result = await useCase(
        studentCardFrontPath: studentCardFrontPath,
        studentCardBackPath: studentCardBackPath,
        firstName: firstName,
        lastName: lastName,
        studentId: studentId,
        faculty: faculty,
        department: department,
      );

      state = result.when(
        success: (_) {
          debugPrint('Rider registration successful');
          return const AsyncValue.data(null);
        },
        error: (failure) {
          debugPrint('Rider registration failed: ${failure.userMessage}');
          return AsyncValue.error(failure.userMessage, StackTrace.current);
        },
      );
    } catch (e) {
      debugPrint('Rider registration exception: $e');
      state = AsyncValue.error(
        'เกิดข้อผิดพลาด: ${e.toString()}',
        StackTrace.current,
      );
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncValue.data(null);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}
