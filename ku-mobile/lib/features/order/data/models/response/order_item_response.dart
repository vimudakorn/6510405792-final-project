import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/domain/entities/order_item.dart';

part 'order_item_response.freezed.dart';

@freezed
class OrderItemResponse with _$OrderItemResponse {
  const factory OrderItemResponse({
    required int orderItemId,
    required int menuId,
    required int quantity,
    required String snapshotMenuName,
    required double snapshotMenuPrice,
    String? snapshotMenuAttrValue,
    required double priceAtPurchase,
    String? additionalRequest,
  }) = _OrderItemResponse;

  const OrderItemResponse._();

  factory OrderItemResponse.fromJson(Map<String, dynamic> json) {
    return OrderItemResponse(
      orderItemId: json['order_item_id'] as int,
      menuId: json['menu_id'] as int,
      quantity: json['quantity'] as int,
      snapshotMenuName: json['snapshot_menu_name'] as String,
      snapshotMenuPrice: (json['snapshot_menu_price'] as num).toDouble(),
      snapshotMenuAttrValue: json['snapshot_menu_attr_value'] as String?,
      priceAtPurchase: (json['price_at_purchase'] as num).toDouble(),
      additionalRequest: json['addtional_request'] as String?,
    );
  }

  OrderItem toEntity() {
    return OrderItem(
      orderItemId: orderItemId,
      menuId: menuId,
      quantity: quantity,
      snapshotMenuName: snapshotMenuName,
      snapshotMenuPrice: snapshotMenuPrice,
      snapshotMenuAttrValue: snapshotMenuAttrValue,
      priceAtPurchase: priceAtPurchase,
      additionalRequest: additionalRequest,
    );
  }
}
