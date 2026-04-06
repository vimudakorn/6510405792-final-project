import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/network/socket_client.dart';
import 'package:mobile_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_app/features/auth/domain/usecase/refresh_token_usecase.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_tracking_room_response.dart';
import 'package:mobile_app/features/order/data/services/order_socket_handler.dart';
import 'package:mobile_app/features/order/presentation/state/order_tracking_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'order_tracking_controller.g.dart';

/// Controller for live order tracking via socket.
///
/// **All order-related socket usage is centralized here:**
/// - [OrderSocketHandler.joinOrderRoom] / [OrderSocketHandler.leaveOrderRoom]
/// - Listeners: [OrderSocketHandler.onJoinedRoom], [OrderSocketHandler.onLeftRoom],
///   [OrderSocketHandler.onOrderTracking], [OrderSocketHandler.onOrderStatusUpdate]
///
/// Pages (e.g. [TrackOrderPage], [RiderOrderTrackingPage], [StoreOrderDetailPage])
/// must only watch [orderTrackingControllerProvider] and must not use
/// [OrderSocketHandler] directly.
///
/// Notification counts and push are handled separately by
/// [NotificationSocketHandler] and [NotificationCountNotifier].
@Riverpod(keepAlive: false)
class OrderTrackingController extends _$OrderTrackingController {
  bool _active = true;

  @override
  OrderTrackingState build(String orderId) {
    ref.onDispose(() {
      _active = false;
      final orderIdInt = int.tryParse(orderId);
      if (orderIdInt != null && orderIdInt > 0) {
        di.sl<OrderSocketHandler>().leaveOrderRoom(orderIdInt);
      }
    });

    final orderIdInt = int.tryParse(orderId);
    if (orderIdInt == null || orderIdInt <= 0) {
      return OrderTrackingState(error: 'Invalid order ID');
    }

    final handler = di.sl<OrderSocketHandler>();

    // Socket handshake must use a newly issued access token from REST only —
    // never reconnect with a previously stored JWT without refresh first.
    if (!di.isMockModeEnabled()) {
      final socket = di.sl<SocketClient>();
      unawaited(() async {
        final authRepo = di.sl<AuthRepository>();
        final refreshResult = await RefreshTokenUseCase(authRepo)();
        if (!_active) return;
        if (!refreshResult.isSuccess) {
          state = state.copyWith(error: refreshResult.failure.userMessage);
          if (kDebugMode) {
            debugPrint(
              'OrderTrackingController: refresh failed before socket, '
              'orderId=$orderIdInt: ${refreshResult.failure.message}',
            );
          }
          return;
        }
        await socket.updateAuthToken();
        final ok = await socket.waitForConnection();
        if (!_active) return;
        if (ok) {
          handler.joinOrderRoom(orderIdInt);
        } else {
          state = state.copyWith(
            error: 'ไม่สามารถเชื่อมต่อแบบเรียลไทม์ได้ กรุณาลองอีกครั้ง',
          );
          if (kDebugMode) {
            debugPrint(
              'OrderTrackingController: socket not ready after updateAuthToken, '
              'orderId=$orderIdInt',
            );
          }
        }
      }());
    } else {
      handler.joinOrderRoom(orderIdInt);
    }

    handler.onJoinedRoom((OrderTrackingRoomResponse response) {
      if (!_active || response.orderId.toString() != orderId) return;
      state = state.copyWith(joinedRoom: true, error: null);
    });

    handler.onLeftRoom((OrderTrackingRoomResponse response) {
      if (!_active || response.orderId.toString() != orderId) return;
      state = state.copyWith(joinedRoom: false);
    });

    handler.onOrderTracking((OrderHistoryDetailResponse res) {
      if (!_active || res.orderId.toString() != orderId) return;
      state = state.copyWith(
        detail: res.toEntity(),
        status: res.status,
        error: null,
      );
    });

    handler.onOrderStatusUpdate((OrderStatusResponse statusResponse) {
      if (!_active || statusResponse.orderId.toString() != orderId) return;
      state = state.copyWith(
        status: statusResponse.status,
        detail: statusResponse.mergeIntoOrder(state.detail),
        error: null,
      );
    });

    return const OrderTrackingState();
  }
}
