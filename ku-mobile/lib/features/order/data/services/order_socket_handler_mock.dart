import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/features/order/data/models/response/customer_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_with_job_offer_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_item_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_tracking_room_response.dart';
import 'package:mobile_app/features/order/data/models/response/store_info_response.dart';
import 'package:mobile_app/features/order/data/services/order_socket_handler.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/core/types/transport_type.dart';

/// Mock implementation of OrderSocketHandler for testing and development
class OrderSocketHandlerMock implements OrderSocketHandler {
  final List<void Function(OrderHistoryDetailResponse)>
  _orderTrackingCallbacks = [];
  final List<void Function(OrderStatusResponse)> _orderStatusUpdateCallbacks =
      [];
  final List<void Function(OrderTrackingRoomResponse)> _joinedRoomCallbacks =
      [];
  final List<void Function(OrderTrackingRoomResponse)> _leftRoomCallbacks = [];
  final List<void Function(OrderHistoryWithJobOfferResponse)>
  _jobOfferCallbacks = [];
  final List<void Function(String? message)> _riderReadyErrorCallbacks = [];
  final List<void Function(int orderId)> _orderScopedCallbacks = [];
  final Set<int> _joinedRooms = {};

  // Simulate network delay
  final Duration _delay = const Duration(milliseconds: 500);

  OrderSocketHandlerMock() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('OrderSocketHandlerMock: Initializing...');
    }
    // Mock sends data once only (no periodic updates) so map/UI don't keep reloading
  }

  void _emitOrderScoped(int orderId) {
    for (final callback in _orderScopedCallbacks) {
      try {
        callback(orderId);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('OrderSocketHandlerMock: Error in order-scoped callback: $e');
        }
      }
    }
  }

  OrderHistoryDetailResponse _generateMockOrderDetail(int orderId) {
    return OrderHistoryDetailResponse(
      orderId: orderId,
      orderedAt: DateTime.now().toIso8601String(),
      customerInfo: CustomerInfoResponse(
        customerId: '550e8400-e29b-41d4-a716-446655440001',
        customerFullName: 'สมชาย ใจดี',
        customerPhoneNumber: '0812345678',
        shippingAddress:
            '123 ถนนพหลโยธิน แขวงลาดยาว เขตจตุจักร กรุงเทพมหานคร 10900',
        shippingAddressName: 'บ้าน',
      ),
      storeInfo: StoreInfoResponse(
        storeId: 1,
        storeName: 'ร้านอาหารไทยอร่อย',
        phoneNumber: '021234567',
        address: '456 ถนนสุขุมวิท กรุงเทพมหานคร',
      ),
      riderInfo: null, // Can be set to a RiderInfoResponse if needed
      status: OrderStatus.preparing,
      paymentType: PaymentType.cash,
      items: [
        OrderItemResponse(
          orderItemId: 1,
          menuId: 101,
          quantity: 2,
          snapshotMenuName: 'ข้าวผัดกุ้ง',
          snapshotMenuPrice: 120.0,
          snapshotMenuAttrValue: null,
          priceAtPurchase: 120.0,
          additionalRequest: null,
        ),
      ],
      transportPrice: 30.0,
      orderType: TransportType.delivery,
      snapshotLatitude: 13.7563,
      snapshotLongitude: 100.5018,
      riderLatitude: 13.7565,
      riderLongitude: 100.5020,
    );
  }

  @override
  void joinOrderRoom(int orderId) {
    if (kDebugMode) {
      debugPrint('OrderSocketHandlerMock: Joining order room: $orderId');
    }

    _joinedRooms.add(orderId);

    // Simulate joined room event, then send order tracking once (page registers callbacks before join)
    Future.delayed(_delay, () {
      final roomData = OrderTrackingRoomResponse(orderId: orderId, message: '');
      for (final callback in _joinedRoomCallbacks) {
        try {
          callback(roomData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('OrderSocketHandlerMock: Error in callback: $e');
          }
        }
      }
      _emitOrderScoped(orderId);
      // Send order detail once so page leaves "waiting for order data" state
      Future.delayed(_delay, () {
        final mockOrder = _generateMockOrderDetail(orderId);
        for (final callback in _orderTrackingCallbacks) {
          try {
            callback(mockOrder);
          } catch (e) {
            if (kDebugMode) {
              debugPrint('OrderSocketHandlerMock: Error in callback: $e');
            }
          }
        }
        _emitOrderScoped(orderId);
      });
    });
  }

  @override
  void rejoinPendingOrderRooms() {
    // No-op in mock; mock does not have real reconnect.
  }

  @override
  void leaveOrderRoom(int orderId) {
    if (kDebugMode) {
      debugPrint('OrderSocketHandlerMock: Leaving order room: $orderId');
    }

    _joinedRooms.remove(orderId);

    // Simulate left room event
    Future.delayed(_delay, () {
      final roomData = OrderTrackingRoomResponse(orderId: orderId, message: '');
      for (final callback in _leftRoomCallbacks) {
        try {
          callback(roomData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('OrderSocketHandlerMock: Error in callback: $e');
          }
        }
      }
      _emitOrderScoped(orderId);
    });
  }

  @override
  void onOrderTracking(void Function(OrderHistoryDetailResponse) callback) {
    _orderTrackingCallbacks.add(callback);
    // Initial order tracking is sent once from joinOrderRoom after joined room
  }

  @override
  void onOrderStatusUpdate(void Function(OrderStatusResponse) callback) {
    _orderStatusUpdateCallbacks.add(callback);
    // Optional: status update is not required for initial map/content; send once from joinOrderRoom if needed
  }

  @override
  void onJoinedRoom(void Function(OrderTrackingRoomResponse) callback) {
    _joinedRoomCallbacks.add(callback);
  }

  @override
  void onLeftRoom(void Function(OrderTrackingRoomResponse) callback) {
    _leftRoomCallbacks.add(callback);
  }

  @override
  void onJobOffer(void Function(OrderHistoryWithJobOfferResponse) callback) {
    _jobOfferCallbacks.add(callback);
  }

  @override
  void onRiderReadyError(void Function(String? message) callback) {
    _riderReadyErrorCallbacks.add(callback);
  }

  @override
  void onOrderScopedEvent(void Function(int orderId) callback) {
    _orderScopedCallbacks.add(callback);
  }

  @override
  void dispose() {
    _orderTrackingCallbacks.clear();
    _orderStatusUpdateCallbacks.clear();
    _joinedRoomCallbacks.clear();
    _leftRoomCallbacks.clear();
    _jobOfferCallbacks.clear();
    _riderReadyErrorCallbacks.clear();
    _orderScopedCallbacks.clear();
    _joinedRooms.clear();
  }
}
