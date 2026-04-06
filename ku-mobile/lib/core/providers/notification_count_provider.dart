import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/providers/template_type_provider.dart';
import 'package:mobile_app/core/types/user_template_type.dart';
import 'package:mobile_app/features/notification/data/services/notification_socket_handler.dart';

part 'notification_count_provider.g.dart';

/// Notification count provider
/// Manages notification counts from Socket.IO events
@Riverpod(keepAlive: true)
class NotificationCountNotifier extends _$NotificationCountNotifier {
  NotificationSocketHandler? _handler;

  /// Last full `notification_counts` payload so we can recompute the badge when
  /// [templateTypeProvider] changes without waiting for the next socket event.
  Map<String, dynamic>? _lastCountsPayload;

  @override
  int build() {
    _handler = di.sl<NotificationSocketHandler>();

    void onCounts(Map<String, dynamic> data) {
      _updateCountFromData(data);
    }

    _handler!.onNotificationCounts(onCounts);
    ref.onDispose(() {
      _handler?.removeNotificationCounts(onCounts);
    });

    ref.listen<UserTemplateType>(templateTypeProvider, (previous, next) {
      if (previous == next) return;
      state = _countForTemplate(ref.read(templateTypeProvider).value);
    });

    return _countForTemplate(ref.read(templateTypeProvider).value);
  }

  int _countForTemplate(String currentRole) {
    return _unreadForRole(_lastCountsPayload, currentRole);
  }

  static int _unreadForRole(Map<String, dynamic>? dataMap, String currentRole) {
    if (dataMap == null) return 0;
    final roleKey = '${currentRole}_notification';
    if (!dataMap.containsKey(roleKey)) return 0;
    final roleData = dataMap[roleKey];
    if (roleData is! Map) return 0;
    final unread = roleData['unread'];
    if (unread is int) return unread;
    return 0;
  }

  /// Copy top-level and per-role maps so cached data is not aliased to socket payload.
  Map<String, dynamic> _snapshotCounts(Map<String, dynamic> source) {
    final out = <String, dynamic>{};
    for (final e in source.entries) {
      final v = e.value;
      if (v is Map<String, dynamic>) {
        out[e.key] = Map<String, dynamic>.from(v);
      } else if (v is Map) {
        out[e.key] = Map<String, dynamic>.from(
          v.map((k, val) => MapEntry(k.toString(), val)),
        );
      } else {
        out[e.key] = v;
      }
    }
    return out;
  }

  void _updateCountFromData(dynamic data) {
    try {
      final dataMap = data as Map<String, dynamic>;
      _lastCountsPayload = _snapshotCounts(dataMap);

      final templateType = ref.read(templateTypeProvider);
      final currentRole = templateType.value;
      final roleCount = _unreadForRole(_lastCountsPayload, currentRole);

      if (kDebugMode) {
        final totalUnread = dataMap['total_unread'] as int? ?? 0;
        debugPrint(
          'NotificationCountNotifier: Received counts - role: $currentRole, count: $roleCount, total_unread: $totalUnread',
        );
        debugPrint('NotificationCountNotifier: Full data: $dataMap');
      }

      state = roleCount;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('NotificationCountNotifier: Error parsing counts: $e');
        debugPrint('NotificationCountNotifier: Data received: $data');
      }
    }
  }

  /// Clear notification count (e.g., when user views notifications)
  void clearCount() {
    state = 0;
  }

  /// Decrease unread by one after a single notification is marked read locally/API.
  void decrementUnread() {
    final next = state - 1;
    state = next < 0 ? 0 : next;
  }
}
