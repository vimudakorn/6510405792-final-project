import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/providers/template_type_provider.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/features/notification/data/models/response/notification_item_response.dart';
import 'package:mobile_app/features/notification/data/services/notification_socket_handler.dart';

class NotificationBannerPayload {
  const NotificationBannerPayload({
    required this.notificationId,
    required this.title,
    required this.message,
    this.type,
    this.role,
    this.imageUrl,
    this.ref,
  });

  final int notificationId;
  final String title;
  final String message;
  final String? type;
  final String? role;
  final String? imageUrl;
  final int? ref;
}

class NotificationBannerNotifier
    extends StateNotifier<NotificationBannerPayload?> {
  NotificationBannerNotifier(this._ref) : super(null) {
    _handler = di.sl<NotificationSocketHandler>();
    _handler.onNotificationPush(_onPush);
  }

  final Ref _ref;
  late final NotificationSocketHandler _handler;
  final List<NotificationBannerPayload> _queue = [];
  final Set<int> _seenIds = <int>{};

  void _onPush(NotificationItemResponse item) {
    final payload = NotificationBannerPayload(
      notificationId: item.notificationId,
      title: item.title,
      message: item.message,
      type: item.type,
      role: item.role,
      imageUrl: item.imageUrl,
      ref: item.ref,
    );

    if (!_shouldShowForCurrentTemplate(payload.role)) return;

    if (_seenIds.contains(payload.notificationId)) return;
    if (state?.notificationId == payload.notificationId) return;
    if (_queue.any((e) => e.notificationId == payload.notificationId)) return;

    _seenIds.add(payload.notificationId);
    if (state == null) {
      state = payload;
      return;
    }
    _queue.add(payload);
  }

  void dismissCurrent() {
    if (_queue.isEmpty) {
      state = null;
      return;
    }
    state = _queue.removeAt(0);
  }

  void clear() {
    _queue.clear();
    state = null;
  }

  bool _shouldShowForCurrentTemplate(String? role) {
    if (role == null || role.trim().isEmpty) {
      return true; // fallback from previous decision: show all when missing role
    }
    final currentTemplate = _ref.read(templateTypeProvider);
    return _normalizeRole(role) == _templateToRole(currentTemplate);
  }

  String _templateToRole(UserTemplateType t) {
    switch (t) {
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

  String _normalizeRole(String role) => role.toLowerCase().trim();
}

final notificationBannerProvider = StateNotifierProvider<
  NotificationBannerNotifier,
  NotificationBannerPayload?
>((ref) {
  final notifier = NotificationBannerNotifier(ref);
  ref.onDispose(notifier.clear);
  return notifier;
});
