import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/data/models/response/customer_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/order_item_response.dart';
import 'package:mobile_app/features/order/data/models/response/rider_info_response.dart';
import 'package:mobile_app/features/order/data/models/response/store_info_response.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/date_time_utils.dart';

part 'order_history_detail_response.freezed.dart';

@freezed
class OrderHistoryDetailResponse with _$OrderHistoryDetailResponse {
  const factory OrderHistoryDetailResponse({
    required int orderId,
    required String orderedAt,
    required CustomerInfoResponse customerInfo,
    required StoreInfoResponse storeInfo,
    RiderInfoResponse? riderInfo,
    required OrderStatus status,
    required PaymentType paymentType,
    required List<OrderItemResponse> items,
    required double transportPrice,
    required TransportType orderType,
    double? snapshotLatitude,
    double? snapshotLongitude,
    double? riderLatitude,
    double? riderLongitude,
    bool? isStoreReviewed,
    bool? isRiderReviewed,
  }) = _OrderHistoryDetailResponse;

  const OrderHistoryDetailResponse._();

  factory OrderHistoryDetailResponse.fromJson(Map<String, dynamic> json) {
    return OrderHistoryDetailResponse(
      orderId: json['order_id'] as int,
      orderedAt: json['ordered_at'] as String,
      customerInfo: CustomerInfoResponse.fromJson(
        json['customer_info'] as Map<String, dynamic>,
      ),
      storeInfo: StoreInfoResponse.fromJson(
        json['store_info'] as Map<String, dynamic>,
      ),
      riderInfo: json['rider_info'] != null
          ? RiderInfoResponse.fromJson(
              json['rider_info'] as Map<String, dynamic>,
            )
          : null,
      status:
          OrderStatus.fromString(json['status'] as String?) ??
          OrderStatus.pending,
      paymentType:
          PaymentType.fromString(json['payment_type'] as String?) ??
          PaymentType.cash,
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (item) =>
                    OrderItemResponse.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      transportPrice: (json['transport_price'] as num).toDouble(),
      orderType:
          TransportType.fromString(json['order_type'] as String?) ??
          TransportType.delivery,
      snapshotLatitude: (json['snapshot_latitude'] as num?)?.toDouble(),
      snapshotLongitude: (json['snapshot_longitude'] as num?)?.toDouble(),
      riderLatitude: (json['rider_latitude'] as num?)?.toDouble(),
      riderLongitude: (json['rider_longitude'] as num?)?.toDouble(),
      isStoreReviewed: json['is_store_reviewed'] as bool? ?? false,
      isRiderReviewed: json['is_rider_reviewed'] as bool? ?? false,
    );
  }

  Order toEntity() {
    // Calculate total price from items
    final calculatedTotalPrice = items.fold<double>(
      0.0,
      (sum, item) => sum + (item.priceAtPurchase * item.quantity),
    );

    return Order(
      orderId: orderId,
      orderedAt: DateTimeUtils.parseUtc(orderedAt),
      status: status,
      paymentType: paymentType,
      orderType: orderType,
      totalPrice: calculatedTotalPrice + transportPrice,
      transportPrice: transportPrice,
      storeId: storeInfo.storeId,
      customerInfo: customerInfo.toEntity(),
      storeInfo: storeInfo.toEntity(),
      riderInfo: riderInfo?.toEntity(),
      items: items.map((e) => e.toEntity()).toList(),
      snapshotLatitude: snapshotLatitude,
      snapshotLongitude: snapshotLongitude,
      riderLatitude: riderLatitude,
      riderLongitude: riderLongitude,
      // Detail view doesn't have these simplified fields
      storeName: storeInfo.storeName,
      shippingInfo: null,
      isStoreReviewed: isStoreReviewed,
      isRiderReviewed: isRiderReviewed,
    );
  }
}
