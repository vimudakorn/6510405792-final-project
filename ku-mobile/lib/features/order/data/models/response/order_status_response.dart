import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/features/order/data/models/response/customer_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/rider_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/store_info_response.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';

part 'order_status_response.freezed.dart';

/// Order status response model used for both HTTP API and Socket events
@freezed
class OrderStatusResponse with _$OrderStatusResponse {
  const factory OrderStatusResponse({
    required int orderId,
    required OrderStatus status,
    required StoreInfoResponse storeInfo,
    RiderInfoResponse? riderInfo,
    required CustomerInfoResponse customerInfo,
  }) = _OrderStatusResponse;

  const OrderStatusResponse._();

  factory OrderStatusResponse.fromJson(Map<String, dynamic> json) {
    final orderIdRaw = json['order_id'];
    final orderId = orderIdRaw is int
        ? orderIdRaw
        : orderIdRaw is num
        ? orderIdRaw.toInt()
        : int.parse(orderIdRaw.toString());

    final storeRaw = json['store_info'];
    final customerRaw = json['customer_info'];
    final riderRaw = json['rider_info'];

    return OrderStatusResponse(
      orderId: orderId,
      status:
          OrderStatus.fromString(json['status']?.toString()) ??
          OrderStatus.pending,
      storeInfo: StoreInfoResponse.fromJson(
        Map<String, dynamic>.from(storeRaw as Map),
      ),
      riderInfo: riderRaw != null
          ? RiderInfoResponse.fromJson(
              Map<String, dynamic>.from(riderRaw as Map),
            )
          : null,
      customerInfo: CustomerInfoResponse.fromJson(
        Map<String, dynamic>.from(customerRaw as Map),
      ),
    );
  }
}

extension OrderStatusResponseMergeIntoOrder on OrderStatusResponse {
  /// Merges socket status fields into [current], or returns a partial [Order]
  /// when [current] is null until a full `order_tracking` payload arrives.
  Order mergeIntoOrder(Order? current) {
    if (current != null) {
      return current.copyWith(
        status: status,
        storeInfo: storeInfo.toEntity(),
        customerInfo: customerInfo.toEntity(),
        riderInfo: riderInfo?.toEntity(),
      );
    }
    return Order(
      orderId: orderId,
      orderedAt: DateTime.now(),
      status: status,
      orderType: TransportType.delivery,
      totalPrice: 0,
      transportPrice: 0,
      storeInfo: storeInfo.toEntity(),
      customerInfo: customerInfo.toEntity(),
      riderInfo: riderInfo?.toEntity(),
    );
  }
}
