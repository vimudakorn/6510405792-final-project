import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/notification/domain/repositories/notification_repository.dart';

class MarkNotificationReadUseCase {
  MarkNotificationReadUseCase(this._repository);

  final NotificationRepository _repository;

  Future<Result<void>> call({required int notificationId}) {
    return _repository.markRead(notificationId: notificationId);
  }
}
