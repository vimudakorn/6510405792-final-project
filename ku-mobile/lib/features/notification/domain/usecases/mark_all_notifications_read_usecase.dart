import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/notification/domain/repositories/notification_repository.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';

class MarkAllNotificationsReadUseCase {
  MarkAllNotificationsReadUseCase(this._repository);

  final NotificationRepository _repository;

  Future<Result<void>> call({required NotificationRole role}) {
    return _repository.markAllRead(role: role);
  }
}
