import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/socket_events.dart';
import 'package:mobile_app/core/di/service_locator.dart' as di;
import 'package:mobile_app/core/network/socket_client.dart';
import 'package:mobile_app/core/providers/socket_client_provider.dart';
import 'package:mobile_app/core/storage/secure_storage.dart';
import 'package:mobile_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/data/services/order_socket_handler.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/presentation/providers/rider_active_order_provider.dart';
import 'package:mobile_app/features/order/domain/entities/job_offer_expiry.dart';
import 'package:mobile_app/features/order/presentation/state/rider_finding_socket_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rider_finding_socket_controller.g.dart';

/// Controller for rider order-finding page socket lifecycle.
///
/// On build (พร้อมรับงาน): in real mode, refreshes access via
/// [AuthRepository.refreshToken] (same contract as `GET /api/v1/auth/token`),
/// then [SocketClient.updateAuthToken] and waits to reconnect before emitting
/// [rider_ready]. Mock mode skips refresh/reconnect and only emits if already
/// connected. List is filled from [job_offer] events.
@Riverpod(keepAlive: false)
class RiderFindingSocketController extends _$RiderFindingSocketController {
  bool _active = true;

  @override
  RiderFindingSocketState build() {
    ref.onDispose(() {
      _active = false;
      _leaveRiderPool();
    });

    unawaited(_joinRiderPoolAsync());

    final orderHandler = di.sl<OrderSocketHandler>();
    orderHandler.onJobOffer((response) {
      if (!_active) return;
      final order = response.order;
      final orderId = response.orderId;
      final expiry = response.jobOfferExpiry;
      final without = state.offeredOrders
          .where((o) => o.orderId != orderId)
          .toList();
      state = state.copyWith(
        offeredOrders: [...without, order],
        pendingJobOffers: {...state.pendingJobOffers, orderId: expiry},
        clearRiderPoolJoinError: state.riderPoolJoinError != null,
      );
    });

    orderHandler.onOrderTracking((OrderHistoryDetailResponse res) {
      if (!_active) return;
      final oid = res.orderId;
      final inPool =
          state.pendingJobOffers.containsKey(oid) ||
          state.offeredOrders.any((o) => o.orderId == oid);
      if (!inPool) return;
      final entity = res.toEntity();
      final without = state.offeredOrders
          .where((o) => o.orderId != oid)
          .toList();
      state = state.copyWith(offeredOrders: [...without, entity]);
    });

    orderHandler.onOrderStatusUpdate((OrderStatusResponse s) {
      if (!_active) return;
      final oid = s.orderId;
      final idx = state.offeredOrders.indexWhere((o) => o.orderId == oid);
      if (idx == -1) return;
      final merged = s.mergeIntoOrder(state.offeredOrders[idx]);
      final next = List<Order>.from(state.offeredOrders);
      next[idx] = merged;
      state = state.copyWith(offeredOrders: next);
    });

    orderHandler.onOrderScopedEvent((oid) {
      if (!_active) return;
      final touches =
          state.pendingJobOffers.containsKey(oid) ||
          state.offeredOrders.any((o) => o.orderId == oid);
      if (touches) ref.invalidate(riderActiveOrderProvider);
    });

    orderHandler.onRiderReadyError((message) {
      if (!_active) return;
      const fallback = 'ไม่สามารถเข้าร่วมการรับงานได้ กรุณาลองใหม่อีกครั้ง';
      state = state.copyWith(
        offeredOrders: const [],
        pendingJobOffers: const {},
        riderPoolJoinError: (message != null && message.isNotEmpty)
            ? message
            : fallback,
      );
    });

    return const RiderFindingSocketState();
  }

  /// Call when user taps "stop receiving" before popping the page.
  void leaveRiderPool() {
    _leaveRiderPool();
  }

  /// Clears the banner/message after `rider_ready_error`.
  void clearRiderPoolJoinError() {
    if (state.riderPoolJoinError == null) return;
    state = state.copyWith(clearRiderPoolJoinError: true);
  }

  /// Remove job offer for [orderId] after rider accepted (or dismissed).
  void clearJobOffer(int orderId) {
    final nextOffers = Map<int, JobOfferExpiry>.from(state.pendingJobOffers)
      ..remove(orderId);
    final nextOrders = state.offeredOrders
        .where((o) => o.orderId != orderId)
        .toList();
    state = state.copyWith(
      offeredOrders: nextOrders,
      pendingJobOffers: nextOffers,
    );
  }

  Future<void> _joinRiderPoolAsync() async {
    if (!_active) return;

    if (!di.isMockModeEnabled()) {
      try {
        final storage = di.sl<SecureStorage>();
        final refresh = await storage.getRefreshToken();
        if (refresh != null && refresh.isNotEmpty) {
          final result = await di.sl<AuthRepository>().refreshToken(refresh);
          if (!_active) return;
          if (result.isSuccess) {
            final socket = di.sl<SocketClient>();
            await socket.updateAuthToken();
            if (!_active) return;
            await socket.waitForConnection();
          }
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint(
            'RiderFindingSocketController: refresh before rider_ready failed: $e',
          );
        }
      }
    }

    if (!_active) return;
    final socketClient = ref.read(socketClientProvider);
    if (socketClient.isConnected) {
      socketClient.emit(SocketEvents.riderReady, {});
    }
  }

  void _leaveRiderPool() {
    try {
      final socketClient = ref.read(socketClientProvider);
      if (socketClient.isConnected) {
        socketClient.emit(SocketEvents.riderNotReady, {});
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('RiderFindingSocketController: _leaveRiderPool error: $e');
      }
    }
  }
}
