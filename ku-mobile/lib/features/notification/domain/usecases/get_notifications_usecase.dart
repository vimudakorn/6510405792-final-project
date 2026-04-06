import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/notification/domain/entities/notification_list_page_result.dart';
import 'package:mobile_app/features/notification/domain/repositories/notification_repository.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';

class GetNotificationsUseCase {
  final NotificationRepository repository;

  GetNotificationsUseCase(this.repository);

  Future<Result<NotificationListPageResult>> call({
    required NotificationRole role,
    required int pageIndex,
    required int pageSize,
  }) async {
    try {
      final result = await repository.getNotificationsPage(
        role: role,
        pageIndex: pageIndex,
        pageSize: pageSize,
      );
      return result.when(
        success: (data) => Result.success(data),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to load notifications: ${e.toString()}',
        ),
      );
    }
  }
}
