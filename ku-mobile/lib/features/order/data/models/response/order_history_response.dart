import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/data/models/response/customer_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/rider_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/store_info_response.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';

part 'order_history_response.freezed.dart';

@freezed
class OrderHistoryResponse with _$OrderHistoryResponse {
  const factory OrderHistoryResponse({
    required int orderId,
    required String orderedAt,
    required String storeName,
    required TransportType orderType,
    required double totalPrice,
    required OrderStatus status,
    required double transportPrice,
    required String shippingInfo,
    StoreInfoResponse? storeInfo,
    CustomerInfoResponse? customerInfo,
    RiderInfoResponse? riderInfo,
  }) = _OrderHistoryResponse;

  const OrderHistoryResponse._();

  factory OrderHistoryResponse.fromJson(Map<String, dynamic> json) {
    return OrderHistoryResponse(
      orderId: json['order_id'] as int,
      orderedAt: json['ordered_at'] as String,
      storeName: json['store_name'] as String,
      orderType:
          TransportType.fromString(json['order_type'] as String?) ??
          TransportType.delivery,
      totalPrice: (json['total_price'] as num).toDouble(),
      status:
          OrderStatus.fromString(json['status'] as String?) ??
          OrderStatus.pending,
      transportPrice: (json['transport_price'] as num).toDouble(),
      shippingInfo: json['shipping_info'] as String? ?? '',
      storeInfo: json['store_info'] != null
          ? StoreInfoResponse.fromJson(
              json['store_info'] as Map<String, dynamic>,
            )
          : null,
      customerInfo: json['customer_info'] != null
          ? CustomerInfoResponse.fromJson(
              json['customer_info'] as Map<String, dynamic>,
            )
          : null,
      riderInfo: json['rider_info'] != null
          ? RiderInfoResponse.fromJson(
              json['rider_info'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Order toEntity() {
    return Order(
      orderId: orderId,
      orderedAt: DateTimeUtils.parseUtc(orderedAt),
      status: status,
      orderType: orderType,
      totalPrice: totalPrice,
      transportPrice: transportPrice,
      storeName: storeName,
      shippingInfo: shippingInfo,
      items: null,
      customerInfo: customerInfo?.toEntity(),
      storeInfo: storeInfo?.toEntity(),
      riderInfo: riderInfo?.toEntity(),
      
    );
  }
}
