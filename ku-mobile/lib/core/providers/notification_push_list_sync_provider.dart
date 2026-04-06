import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/providers/template_type_provider.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/features/notification/data/models/response/notification_item_response.dart';
import 'package:mobile_app/features/notification/data/services/notification_socket_handler.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';
import 'package:mobile_app/features/notification/presentation/controllers/notification_list_controller.dart';

final notificationPushListSyncProvider = Provider<void>((ref) {
  final handler = di.sl<NotificationSocketHandler>();

  void onPush(NotificationItemResponse item) {
    final roleRaw = item.role;
    if (roleRaw == null || roleRaw.trim().isEmpty) {
      return; // strict rule from requirement: no role => do not append list
    }
    final template = ref.read(templateTypeProvider);
    final pushRole = _normalizeRole(roleRaw);
    if (pushRole != _templateToRole(template)) return;

    final role = _toNotificationRole(pushRole);
    if (role == null) return;

    ref
        .read(notificationListControllerProvider(role).notifier)
        .appendFromPush(item.toEntity());
  }

  handler.onNotificationPush(onPush);
});

String _normalizeRole(String value) => value.toLowerCase().trim();

String _templateToRole(UserTemplateType template) {
  switch (template) {
    case UserTemplateType.user:
      return 'user';
    case UserTemplateType.store:
      return 'store';
    case UserTemplateType.admin:
      return 'admin';
    case UserTemplateType.rider:
      return 'rider';
  }
}

NotificationRole? _toNotificationRole(String role) {
  switch (role) {
    case 'user':
      return NotificationRole.user;
    case 'store':
      return NotificationRole.store;
    case 'admin':
      return NotificationRole.admin;
    case 'rider':
      return NotificationRole.rider;
    default:
      return null;
  }
}
