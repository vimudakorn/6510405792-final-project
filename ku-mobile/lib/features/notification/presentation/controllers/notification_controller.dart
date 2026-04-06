// import 'package:mobile_app/features/notification/domain/entities/notification.dart';
// import 'package:riverpod_annotation/riverpod_annotation.dart';

// /// Notification state
// class NotificationState {
//   final List<NotificationEntity> notifications;
//   final int unreadCount;
//   final NotificationEntity? newNotification;
//   final List<NotificationEntity>
//   newNotifications; // Add new notification items
//   final int allCount; // Add allCount
//   final bool isConnected;
//   final String? error;
//   final List<String> logs;
//   final bool isLoading;
//   final bool hasReachedMax;
//   final int currentPage;
//   final int totalPages;

//   const NotificationState({
//     this.notifications = const [],
//     this.unreadCount = 0,
//     this.newNotification,
//     this.newNotifications = const [], // Add new notification items
//     this.allCount = 0, // Add allCount
//     this.isConnected = false,
//     this.error,
//     this.logs = const [],
//     this.isLoading = false,
//     this.hasReachedMax = false,
//     this.currentPage = 1,
//     this.totalPages = 1,
//   });

//   NotificationState copyWith({
//     List<NotificationEntity>? notifications,
//     NotificationEntity? newNotification,
//     List<NotificationEntity>? newNotifications,
//     int? unreadCount,
//     int? allCount, // Add allCount
//     bool? isConnected,
//     String? error,
//     List<String>? logs,
//     bool? isLoading,
//     bool? hasReachedMax,
//     int? currentPage,
//     int? totalPages,
//   }) {
//     return NotificationState(
//       notifications: notifications ?? this.notifications,
//       unreadCount: unreadCount ?? this.unreadCount,
//       newNotification: newNotification ?? this.newNotification,
//       newNotifications: newNotifications ?? this.newNotifications,
//       allCount: allCount ?? this.allCount, // Add allCount
//       isConnected: isConnected ?? this.isConnected,
//       error: error,
//       logs: logs ?? this.logs,
//       isLoading: isLoading ?? this.isLoading,
//       hasReachedMax: hasReachedMax ?? this.hasReachedMax,
//       currentPage: currentPage ?? this.currentPage,
//       totalPages: totalPages ?? this.totalPages,
//     );
//   }
// }

// @riverpod
// NotificationRepository notificationRepository(Ref ref) {
//   return sl<NotificationRepository>();
// }

// // @riverpod
// // NotificationPage searchPagingUseCase(Ref ref) {
// //   return SearchPagingUseCase(ref.watch(notificationRepositoryProvider));
// // }

// @Riverpod(keepAlive: true)
// class NotificationNotifier extends _$NotificationNotifier {
//   late final SocketClient _socketClient;
//   bool _isDisposed = false;
//   bool _isInitialized = false;
//   Timer? _autoClearTimer;

//   @override
//   NotificationState build() {
//     _socketClient = sl<SocketClient>();
//     _setupSocketListeners();
//     _isInitialized = true;
//     return const NotificationState();
//   }

//   NotificationRepository get _notificationRepository =>
//       ref.read(notificationRepositoryProvider);

//   /// Get notifications with pagination
//   Future<void> getNotifications({int page = 1, int limit = 10}) async {
//     if (_isDisposed || !_isInitialized) {
//       return;
//     }

//     // Don't load if already loading or reached max
//     if (state.isLoading || (state.hasReachedMax && page > 1)) {
//       return;
//     }

//     // Reset state for page 1
//     if (page == 1) {
//       state = state.copyWith(
//         notifications: [],
//         hasReachedMax: false,
//         currentPage: 1,
//         totalPages: 1,
//         isLoading: false,
//         error: null,
//       );
//     }

//     state = state.copyWith(isLoading: true, error: null);

//     try {
//       final result = await _notificationRepository.searchPaging(
//         offset: page,
//         limit: limit,
//       );

//       result.fold(
//         onSuccess: (newNotifications) {
//           final hasReachedMax = newNotifications.length < limit;
//           final totalPages = hasReachedMax ? page : page + 1;

//           List<NotificationEntity> updatedNotifications;
//           if (page == 1) {
//             // First page - replace all notifications
//             updatedNotifications = newNotifications;
//           } else {
//             // Subsequent pages - append to existing notifications
//             updatedNotifications = [
//               ...state.notifications,
//               ...newNotifications,
//             ];
//           }

//           state = state.copyWith(
//             notifications: updatedNotifications,
//             isLoading: false,
//             hasReachedMax: hasReachedMax,
//             currentPage: page,
//             totalPages: totalPages,
//           );
//         },
//         onFailure: (error) {
//           state = state.copyWith(error: error.toString(), isLoading: false);
//         },
//       );
//     } catch (e) {
//       state = state.copyWith(error: e.toString(), isLoading: false);
//     }
//   }

//   /// Load next page
//   Future<void> loadNextPage() async {
//     if (state.hasReachedMax || state.isLoading) return;
//     await getNotifications(page: state.currentPage + 1);
//   }

//   /// Refresh notifications (load first page)
//   Future<void> refreshNotifications() async {
//     // Reset state first
//     state = state.copyWith(
//       notifications: [],
//       hasReachedMax: false,
//       currentPage: 1,
//       totalPages: 1,
//       isLoading: false,
//       error: null,
//     );
//     await getNotifications(page: 1);
//   }

//   /// Setup socket event listeners
//   void _setupSocketListeners() {
//     _socketClient.onUnreadCount = (count) {
//       if (_isDisposed) return;
//       state = state.copyWith(unreadCount: count);
//       _addLog('Unread count updated: $count');
//     };

//     _socketClient.onAllCount = (count) {
//       if (_isDisposed) return;
//       state = state.copyWith(allCount: count);
//       _addLog('All count updated: $count');
//     };

//     _socketClient.onNewNotification = (notificationJson) {
//       if (_isDisposed) return;

//       try {
//         // Handle notificationJson based on its type
//         dynamic notificationMap;

//         if (notificationJson is Map<String, dynamic>) {
//           notificationMap = notificationJson;
//         } else {
//           // Try to parse as JSON first, if fails, try Dart Map string format
//           try {
//             notificationMap = json.decode(notificationJson);
//           } catch (e) {
//             // If JSON parsing fails, try Dart Map string format
//             notificationMap = DartMapParser.parse(notificationJson);
//           }
//         }

//         final map = notificationMap as Map<String, dynamic>;

//         final notification = NotificationModel.fromJson(map).toEntity();

//         // Add to beginning of list immediately
//         final updatedNotifications = [notification, ...state.notifications];

//         // Clear previous new notifications and add only the current one
//         // This ensures only the latest notification gets animation
//         final updatedNewNotifications = [notification];

//         debugPrint(
//           '🔔 New notification received: ${notification.notificationId} - ${notification.title}',
//         );

//         state = state.copyWith(
//           notifications: updatedNotifications,
//           newNotification: notification,
//           newNotifications: updatedNewNotifications,
//         );

//         // Auto-clear newNotification after 5 seconds
//         _autoClearTimer?.cancel();
//         _autoClearTimer = Timer(const Duration(seconds: 5), () {
//           if (!_isDisposed && _isInitialized) {
//             state = state.copyWith(newNotification: null);
//           }
//         });
//       } catch (e) {
//         _addLog('Error parsing new notification: $e');
//       }
//     };

//     _socketClient.onError = (error) {
//       if (_isDisposed) return;
//       state = state.copyWith(error: error);
//       _addLog('Error: $error');
//     };

//     _socketClient.onDisconnect = (reason) {
//       if (_isDisposed) return;
//       state = state.copyWith(isConnected: false);
//       _addLog('Disconnected: $reason');
//     };

//     _socketClient.onLog = (message) {
//       if (_isDisposed) return;
//       _addLog(message);
//     };

//     // Update connection status
//     _updateConnectionStatus();
//   }

//   /// Add log message
//   void _addLog(String message) {
//     if (_isDisposed || !_isInitialized) return;

//     final updatedLogs = [...state.logs, message];
//     // Keep only last 100 logs to prevent memory issues
//     final logsToKeep = updatedLogs.length > 100
//         ? updatedLogs.sublist(updatedLogs.length - 100)
//         : updatedLogs;

//     state = state.copyWith(logs: logsToKeep);
//   }

//   /// Update connection status
//   void _updateConnectionStatus() {
//     if (_isDisposed || !_isInitialized) return;
//     state = state.copyWith(isConnected: _socketClient.isConnected);
//   }

//   /// Public method to update connection status (called by socket provider)
//   void updateConnectionStatus() {
//     _updateConnectionStatus();
//   }

//   /// Connect to socket
//   Future<void> connect() async {
//     if (_isDisposed || !_isInitialized) {
//       _addLog('Provider not ready, skipping connect');
//       return;
//     }

//     _addLog('Attempting to connect...');
//     await _socketClient.connect();
//     _updateConnectionStatus();
//   }

//   /// Disconnect from socket
//   void disconnect() {
//     if (_isDisposed || !_isInitialized) return;

//     _socketClient.disconnect();
//     state = state.copyWith(
//       isConnected: false,
//       notifications: [],
//       unreadCount: 0,
//       allCount: 0, // Reset allCount
//     );
//     _addLog('Manually disconnected from server');
//   }

//   /// Request unread notifications
//   void requestUnreadNotifications() {
//     if (_isDisposed || !_isInitialized) return;
//     _addLog('Socket client no longer supports requestUnreadNotifications');
//   }

//   /// Send test notification
//   Future<void> sendTestNotification() async {
//     if (_isDisposed || !_isInitialized) return;
//     _addLog('Socket client no longer supports sendTestNotification');
//   }

//   /// Mark notification as read
//   void markAsRead(int notificationId) {
//     if (_isDisposed || !_isInitialized) return;

//     final updatedNotifications = state.notifications.map((notification) {
//       if (notification.notificationId == notificationId) {
//         return notification.copyWith(read: true);
//       }
//       return notification;
//     }).toList();

//     final unreadCount = updatedNotifications.where((n) => !n.read).length;

//     state = state.copyWith(
//       notifications: updatedNotifications,
//       unreadCount: unreadCount,
//     );
//   }

//   /// Clear all notifications
//   void clearNotifications() {
//     if (_isDisposed || !_isInitialized) return;

//     state = state.copyWith(notifications: [], unreadCount: 0);
//     _addLog('Notifications cleared');
//   }

//   /// Clear error
//   void clearError() {
//     if (_isDisposed || !_isInitialized) return;
//     state = state.copyWith(error: null);
//   }

//   /// Clear logs
//   void clearLogs() {
//     if (_isDisposed || !_isInitialized) return;
//     state = state.copyWith(logs: []);
//   }

//   /// Clear new notification (called after notification is shown)
//   void clearNewNotification() {
//     if (_isDisposed || !_isInitialized) return;
//     debugPrint('🔔 NotificationController: clearNewNotification called');
//     state = state.copyWith(newNotification: null);
//   }

//   /// Clear all new notifications (called after notifications are shown)
//   void clearAllNewNotifications() {
//     if (_isDisposed || !_isInitialized) return;
//     debugPrint('🔔 NotificationController: clearAllNewNotifications called');
//     state = state.copyWith(newNotification: null, newNotifications: []);
//   }

//   /// Clear specific notification from newNotifications list
//   void clearSpecificNotification(int notificationId) {
//     if (_isDisposed || !_isInitialized) return;
//     debugPrint('🔔 Clearing specific notification: $notificationId');

//     final updatedNewNotifications = state.newNotifications
//         .where((notification) => notification.notificationId != notificationId)
//         .toList();

//     state = state.copyWith(newNotifications: updatedNewNotifications);
//   }

//   /// Dispose resources
//   void dispose() {
//     _isDisposed = true;
//     _autoClearTimer?.cancel();
//     _socketClient.disconnect();
//     _socketClient.dispose();
//   }
// }
