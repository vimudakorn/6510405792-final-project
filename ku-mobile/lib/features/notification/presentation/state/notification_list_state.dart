import 'package:mobile_app/features/notification/domain/entities/notification.dart';

class NotificationListUiState {
  const NotificationListUiState({
    this.items = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.errorMessage,
    this.nextPageIndex = 0,
  });

  final List<NotificationEntity> items;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? errorMessage;
  final int nextPageIndex;

  factory NotificationListUiState.initial() => const NotificationListUiState(
        isLoading: true,
        hasMore: true,
        nextPageIndex: 0,
      );

  NotificationListUiState copyWith({
    List<NotificationEntity>? items,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? errorMessage,
    bool clearErrorMessage = false,
    int? nextPageIndex,
  }) {
    return NotificationListUiState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      nextPageIndex: nextPageIndex ?? this.nextPageIndex,
    );
  }
}
