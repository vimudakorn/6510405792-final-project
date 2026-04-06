import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/constants/socket_events.dart';
import 'package:mobile_app/core/network/socket_client.dart';
import 'package:mobile_app/core/services/connection_socket_handler.dart';
import 'package:mobile_app/features/auth/domain/entities/token.dart';
import 'package:mobile_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_detail_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_history_with_job_offer_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_status_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_tracking_room_response.dart';
import 'package:mobile_app/features/order/data/services/order_socket_handler.dart';

/// Real implementation of OrderSocketHandler
class OrderSocketHandlerImpl implements OrderSocketHandler {
  final SocketClient _socketClient;
  final ConnectionSocketHandler _connectionHandler;
  final AuthRepository _authRepository;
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
  final Set<int> _pendingOrderIds = {};

  OrderSocketHandlerImpl({
    required SocketClient socketClient,
    required ConnectionSocketHandler connectionHandler,
    required AuthRepository authRepository,
  }) : _socketClient = socketClient,
       _connectionHandler = connectionHandler,
       _authRepository = authRepository {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('OrderSocketHandler: Initializing...');
    }
    _setupListeners();
    _connectionHandler.onWelcome((_) => rejoinPendingOrderRooms());
  }

  void _setupListeners() {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: Setting up listeners for order_tracking, order_status_update, joined_room, left_room',
      );
    }

    // Listen to order_tracking event
    _socketClient.on(SocketEvents.orderTracking, (data) {
      _notifyOrderTracking(data);
    });

    // Listen to order_status_update event
    _socketClient.on(SocketEvents.orderStatusUpdate, (data) {
      _notifyOrderStatusUpdate(data);
    });

    // Listen to joined_room event
    _socketClient.on(SocketEvents.joinedRoom, (data) {
      _notifyJoinedRoom(data);
    });

    // Listen to left_room event
    _socketClient.on(SocketEvents.leftRoom, (data) {
      _notifyLeftRoom(data);
    });

    // Listen to job_offer event (rider: order offered with expires)
    _socketClient.on(SocketEvents.jobOffer, (data) {
      _notifyJobOffer(data);
    });

    _socketClient.on(SocketEvents.riderReadyAck, (data) {
      unawaited(_applyRiderReadyAckTokens(data));
    });

    _socketClient.on(SocketEvents.riderReadyError, (data) {
      _notifyRiderReadyError(data);
    });

    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint('OrderSocketHandler: Listeners setup completed');
    }
  }

  String? _parseRiderReadyErrorMessage(dynamic data) {
    if (data == null) return null;
    if (data is String) return data.isEmpty ? null : data;
    if (data is! Map) return null;
    final raw = Map<String, dynamic>.from(data);
    final nested = raw['data'];
    final map = nested is Map ? Map<String, dynamic>.from(nested) : raw;
    final msg =
        map['message'] as String? ??
        map['error'] as String? ??
        map['msg'] as String?;
    if (msg == null || msg.isEmpty) return null;
    return msg;
  }

  void _emitOrderScoped(int orderId) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: order-scoped activity ($orderId) → ${_orderScopedCallbacks.length} callback(s)',
      );
    }
    for (final callback in _orderScopedCallbacks) {
      try {
        callback(orderId);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('OrderSocketHandler: Error in order-scoped callback: $e');
        }
      }
    }
  }

  void _notifyRiderReadyError(dynamic data) {
    final message = _parseRiderReadyErrorMessage(data);
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: rider_ready_error (${_riderReadyErrorCallbacks.length} callback(s)): $message',
      );
    }
    for (final callback in _riderReadyErrorCallbacks) {
      try {
        callback(message);
      } catch (e) {
        if (kDebugMode) {
          debugPrint(
            'OrderSocketHandler: Error in rider_ready_error callback: $e',
          );
        }
      }
    }
  }

  void _notifyJobOffer(dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: Received job_offer with ${_jobOfferCallbacks.length} callback(s)',
      );
    }

    try {
      final parsedData = OrderHistoryWithJobOfferResponse.fromJson(
        data as Map<String, dynamic>,
      );
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'OrderSocketHandler: Parsed job_offer to OrderHistoryWithJobOfferResponse (expires_at_unix: ${parsedData.jobOffer.expiresAtUnix}, expires_in_seconds: ${parsedData.jobOffer.expiresInSeconds})',
        );
      }

      for (final callback in _jobOfferCallbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('OrderSocketHandler: Error in job_offer callback: $e');
          }
        }
      }

      _emitOrderScoped(parsedData.orderId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OrderSocketHandler: Error parsing job_offer data: $e');
      }
    }
  }

  void _notifyOrderTracking(dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: Received order_tracking with ${_orderTrackingCallbacks.length} callback(s)',
      );
    }

    try {
      final parsedData = OrderHistoryDetailResponse.fromJson(
        data as Map<String, dynamic>,
      );
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'OrderSocketHandler: Parsed order_tracking to OrderHistoryDetailResponse',
        );
      }

      for (final callback in _orderTrackingCallbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint(
              'OrderSocketHandler: Error in order_tracking callback: $e',
            );
          }
        }
      }

      _emitOrderScoped(parsedData.orderId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OrderSocketHandler: Error parsing order_tracking data: $e');
      }
    }
  }

  void _notifyOrderStatusUpdate(dynamic data) {
    if (kDebugMode) {
      debugPrint(
        'OrderSocketHandler: order_status_update IN '
        'type=${data.runtimeType} callbacks=${_orderStatusUpdateCallbacks.length}',
      );
      if (AppConstants.enableNetworkLogs) {
        debugPrint('OrderSocketHandler: order_status_update raw=$data');
      }
    }

    try {
      // Socket payloads are often Map<dynamic, dynamic> — coerce, do not cast.
      late final Map<String, dynamic> dataMap;
      if (data is List && data.isNotEmpty) {
        final first = data[0];
        if (first is! Map) {
          throw FormatException(
            'order_status_update list[0] expected Map, got ${first.runtimeType}',
          );
        }
        dataMap = Map<String, dynamic>.from(first);
        if (kDebugMode && AppConstants.enableNetworkLogs) {
          debugPrint(
            'OrderSocketHandler: order_status_update used array[0] as Map',
          );
        }
      } else if (data is Map) {
        dataMap = Map<String, dynamic>.from(data);
      } else {
        throw FormatException(
          'order_status_update expected List or Map, got ${data.runtimeType}',
        );
      }

      final parsedData = OrderStatusResponse.fromJson(dataMap);
      if (kDebugMode) {
        debugPrint(
          'OrderSocketHandler: order_status_update PARSED '
          'order_id=${parsedData.orderId} status=${parsedData.status.value}',
        );
      }

      for (final callback in _orderStatusUpdateCallbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint(
              'OrderSocketHandler: Error in order_status_update callback: $e',
            );
          }
        }
      }

      _emitOrderScoped(parsedData.orderId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'OrderSocketHandler: Error parsing order_status_update data: $e',
        );
      }
    }
  }

  void _notifyJoinedRoom(dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: Received joined_room with ${_joinedRoomCallbacks.length} callback(s)',
      );
    }

    try {
      final parsedData = OrderTrackingRoomResponse.fromJson(
        data as Map<String, dynamic>,
      );
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'OrderSocketHandler: Parsed joined_room to OrderTrackingRoomResponse',
        );
      }

      for (final callback in _joinedRoomCallbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('OrderSocketHandler: Error in joined_room callback: $e');
          }
        }
      }

      _emitOrderScoped(parsedData.orderId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OrderSocketHandler: Error parsing joined_room data: $e');
      }
    }
  }

  void _notifyLeftRoom(dynamic data) {
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: Received left_room with ${_leftRoomCallbacks.length} callback(s)',
      );
    }

    try {
      final parsedData = OrderTrackingRoomResponse.fromJson(
        data as Map<String, dynamic>,
      );
      if (kDebugMode && AppConstants.enableNetworkLogs) {
        debugPrint(
          'OrderSocketHandler: Parsed left_room to OrderTrackingRoomResponse',
        );
      }

      for (final callback in _leftRoomCallbacks) {
        try {
          callback(parsedData);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('OrderSocketHandler: Error in left_room callback: $e');
          }
        }
      }

      _emitOrderScoped(parsedData.orderId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OrderSocketHandler: Error parsing left_room data: $e');
      }
    }
  }

  @override
  void joinOrderRoom(int orderId) {
    _pendingOrderIds.add(orderId);
    if (!_socketClient.isConnected) {
      if (kDebugMode) {
        debugPrint(
          'OrderSocketHandler: Cannot join room, socket not connected',
        );
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('OrderSocketHandler: Joining order room: $orderId');
    }

    _socketClient.emit(SocketEvents.joinOrderRoom, {'order_id': orderId});
  }

  @override
  void leaveOrderRoom(int orderId) {
    _pendingOrderIds.remove(orderId);
    if (!_socketClient.isConnected) {
      if (kDebugMode) {
        debugPrint(
          'OrderSocketHandler: Cannot leave room, socket not connected',
        );
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('OrderSocketHandler: Leaving order room: $orderId');
    }

    _socketClient.emit(SocketEvents.leaveOrderRoom, {'order_id': orderId});
  }

  @override
  void rejoinPendingOrderRooms() {
    if (!_socketClient.isConnected || _pendingOrderIds.isEmpty) return;
    if (kDebugMode && AppConstants.enableNetworkLogs) {
      debugPrint(
        'OrderSocketHandler: Re-joining ${_pendingOrderIds.length} order room(s) after reconnect',
      );
    }
    for (final orderId in _pendingOrderIds) {
      _socketClient.emit(SocketEvents.joinOrderRoom, {'order_id': orderId});
    }
  }

  @override
  void onOrderTracking(void Function(OrderHistoryDetailResponse) callback) {
    _orderTrackingCallbacks.add(callback);
  }

  @override
  void onOrderStatusUpdate(void Function(OrderStatusResponse) callback) {
    _orderStatusUpdateCallbacks.add(callback);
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

  Map<String, dynamic>? _parseRiderReadyAckPayload(dynamic data) {
    if (data is! Map) return null;
    final raw = Map<String, dynamic>.from(data);
    final nested = raw['data'];
    if (nested is Map) {
      return Map<String, dynamic>.from(nested);
    }
    return raw;
  }

  Future<void> _applyRiderReadyAckTokens(dynamic data) async {
    try {
      final map = _parseRiderReadyAckPayload(data);
      if (map == null) return;
      final access =
          map['access_token'] as String? ?? map['accessToken'] as String?;
      if (access == null || access.isEmpty) return;
      final refresh =
          map['refresh_token'] as String? ?? map['refreshToken'] as String?;
      final stored = await _authRepository.getStoredToken();
      final existingRefresh = stored.isSuccess && stored.data != null
          ? stored.data!.refreshToken
          : '';
      final refreshToSave = (refresh != null && refresh.isNotEmpty)
          ? refresh
          : existingRefresh;
      final persistResult = await _authRepository.persistToken(
        Token(accessToken: access, refreshToken: refreshToSave),
      );
      if (!persistResult.isSuccess && kDebugMode) {
        debugPrint(
          'OrderSocketHandler: rider_ready_ack persistToken failed: '
          '${persistResult.failure.userMessage}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'OrderSocketHandler: rider_ready_ack token apply failed: $e',
        );
      }
    }
  }

  @override
  void dispose() {
    _socketClient.off(SocketEvents.orderTracking);
    _socketClient.off(SocketEvents.orderStatusUpdate);
    _socketClient.off(SocketEvents.joinedRoom);
    _socketClient.off(SocketEvents.leftRoom);
    _socketClient.off(SocketEvents.jobOffer);
    _socketClient.off(SocketEvents.riderReadyAck);
    _socketClient.off(SocketEvents.riderReadyError);
    _orderTrackingCallbacks.clear();
    _orderStatusUpdateCallbacks.clear();
    _joinedRoomCallbacks.clear();
    _leftRoomCallbacks.clear();
    _jobOfferCallbacks.clear();
    _riderReadyErrorCallbacks.clear();
    _orderScopedCallbacks.clear();
    _pendingOrderIds.clear();
  }
}
