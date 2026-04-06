import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_item.freezed.dart';

@freezed
class OrderItem with _$OrderItem {
  const factory OrderItem({
    required int orderItemId,
    required int menuId,
    required int quantity,
    required String snapshotMenuName,
    required double snapshotMenuPrice,
    String? snapshotMenuAttrValue,
    required double priceAtPurchase,
    String? additionalRequest,
  }) = _OrderItem;
}
