import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/domain/entities/customer_info.dart';
import 'package:mobile_app/features/order/domain/entities/order_item.dart';
import 'package:mobile_app/features/order/domain/entities/rider_info.dart';
import 'package:mobile_app/features/order/domain/entities/store_info.dart';
import 'package:mobile_app/features/order/domain/types/order_status.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/core/types/transport_type.dart';

part 'order.freezed.dart';

@freezed
class Order with _$Order {
  const factory Order({
    // Core properties
    required int orderId,
    required DateTime orderedAt,
    required OrderStatus status,
    PaymentType? paymentType,
    required TransportType orderType,

    // Pricing
    required double totalPrice,
    required double transportPrice,
    double? discount,
    double? subTotal,

    // Store information (nullable for different views)
    int? storeId,
    String? storeName, // For list view
    StoreInfo? storeInfo, // Full info for detail view
    // Customer information (nullable for list view)
    int? profileId,
    CustomerInfo? customerInfo, // Full info for detail view
    // Rider information (nullable until rider is assigned)
    RiderInfo? riderInfo,
    // Items (nullable for list view)
    List<OrderItem>? items,

    // Location
    String? shippingInfo, // For list view
    double? snapshotLatitude,
    double? snapshotLongitude,
    double? riderLatitude,
    double? riderLongitude,

    bool? isStoreReviewed,
    bool? isRiderReviewed,
  }) = _Order;

  const Order._();

  /// Check if this order has full detail information
  bool get isDetailView =>
      items != null && customerInfo != null && storeInfo != null;

  /// Check if this order is in list view format
  bool get isListView =>
      items == null && customerInfo == null && storeInfo == null;
}
