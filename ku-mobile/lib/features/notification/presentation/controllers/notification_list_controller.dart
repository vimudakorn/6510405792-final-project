import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/providers/notification_count_provider.dart';
import 'package:mobile_app/features/notification/domain/entities/notification.dart';
import 'package:mobile_app/features/notification/domain/repositories/notification_repository.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';
import 'package:mobile_app/features/notification/domain/usecases/get_notifications_usecase.dart';
import 'package:mobile_app/features/notification/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:mobile_app/features/notification/domain/usecases/mark_notification_read_usecase.dart';
import 'package:mobile_app/features/notification/presentation/state/notification_list_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_list_controller.g.dart';

@riverpod
class NotificationListController extends _$NotificationListController {
  static const int _pageSize = 20;

  @override
  NotificationListUiState build(NotificationRole role) {
    Future.microtask(() => loadFirstPage());
    return NotificationListUiState.initial();
  }

  Future<void> loadFirstPage() async {
    state = NotificationListUiState.initial();
    try {
      final result = await GetNotificationsUseCase(
        sl<NotificationRepository>(),
      )(role: role, pageIndex: 0, pageSize: _pageSize);
      result.when(
        success: (page) {
          state = state.copyWith(
            items: page.items,
            hasMore: page.hasMore,
            isLoading: false,
            nextPageIndex: 1,
            clearErrorMessage: true,
          );
        },
        error: (failure) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: failure.userMessage,
          );
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error loading notifications: $error');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'เกิดข้อผิดพลาดที่ไม่คาดคิด',
      );
      debugPrint('$stackTrace');
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (!current.hasMore || current.isLoadingMore || current.isLoading) {
      return;
    }
    state = current.copyWith(isLoadingMore: true);
    try {
      final result = await GetNotificationsUseCase(
        sl<NotificationRepository>(),
      )(role: role, pageIndex: current.nextPageIndex, pageSize: _pageSize);
      result.when(
        success: (page) {
          state = state.copyWith(
            items: [...state.items, ...page.items],
            hasMore: page.hasMore,
            isLoadingMore: false,
            nextPageIndex: state.nextPageIndex + 1,
          );
        },
        error: (failure) {
          state = state.copyWith(isLoadingMore: false);
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error loading more notifications: $error');
      state = state.copyWith(isLoadingMore: false);
      debugPrint('$stackTrace');
    }
  }

  Future<void> refresh() async {
    state = NotificationListUiState.initial();
    try {
      final result = await GetNotificationsUseCase(
        sl<NotificationRepository>(),
      )(role: role, pageIndex: 0, pageSize: _pageSize);
      result.when(
        success: (page) {
          state = state.copyWith(
            items: page.items,
            hasMore: page.hasMore,
            isLoading: false,
            nextPageIndex: 1,
            clearErrorMessage: true,
          );
        },
        error: (failure) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: failure.userMessage,
          );
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error refreshing notifications: $error');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'เกิดข้อผิดพลาดที่ไม่คาดคิด',
      );
      debugPrint('$stackTrace');
    }
  }

  Future<void> markAllRead() async {
    final result = await MarkAllNotificationsReadUseCase(
      sl<NotificationRepository>(),
    )(role: role);
    result.when(
      success: (_) {
        ref.read(notificationCountNotifierProvider.notifier).clearCount();
        state = state.copyWith(
          items: state.items.map((n) => n.copyWith(read: true)).toList(),
        );
      },
      error: (failure) =>
          debugPrint('markAllRead failed: ${failure.userMessage}'),
    );
  }

  Future<void> markNotificationRead(int notificationId) async {
    final idx = state.items.indexWhere(
      (n) => n.notificationId == notificationId,
    );
    if (idx < 0) return;
    final current = state.items[idx];
    if (current.read) return;

    final result = await MarkNotificationReadUseCase(
      sl<NotificationRepository>(),
    )(notificationId: notificationId);
    result.when(
      success: (_) {
        ref.read(notificationCountNotifierProvider.notifier).decrementUnread();
        final list = [...state.items];
        list[idx] = current.copyWith(read: true);
        state = state.copyWith(items: list);
      },
      error: (failure) => debugPrint('markRead failed: ${failure.userMessage}'),
    );
  }

  void appendFromPush(NotificationEntity notification) {
    final exists = state.items.any(
      (item) => item.notificationId == notification.notificationId,
    );
    if (exists) return;
    state = state.copyWith(
      items: [notification, ...state.items],
      clearErrorMessage: true,
    );
  }
}
